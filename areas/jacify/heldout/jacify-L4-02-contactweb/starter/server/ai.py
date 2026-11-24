"""The two model-backed features: a contact's brief, and questions answered from the network."""

import json
from typing import Optional

from pydantic import BaseModel, Field, ValidationError

from db import query
from llm import chat
from store import _names, _neighbour_ids, _person_row


class Brief(BaseModel):
    headline: str
    topics: list[str] = Field(description="Up to three lowercase topics to talk about.")


BRIEF_SYSTEM = "Write a short brief about one contact. Reply with JSON only."
ASK_SYSTEM = "Answer a question about the user's contacts."

WHO_KNOWS_TOOL = {
    "type": "function",
    "function": {
        "name": "who_knows",
        "description": "List the names of the people connected to the contact with this name.",
        "parameters": {
            "type": "object",
            "properties": {"name": {"type": "string"}},
            "required": ["name"],
        },
    },
}


def person_brief(user_id: int, person_id: str) -> Optional[Brief]:
    row = _person_row(user_id, person_id)
    if row is None:
        return None
    friends = sorted(_names(_neighbour_ids(row["id"])).values(), key=str.lower)
    messages = [
        {"role": "system", "content": BRIEF_SYSTEM},
        {
            "role": "user",
            "content": f"Name: {row['name']}\nAbout: {row['about']}\nConnections: {', '.join(friends)}",
        },
    ]
    reply = chat(messages, json_schema=Brief.model_json_schema())
    try:
        return Brief(**json.loads(reply["content"]))
    except (json.JSONDecodeError, ValidationError, TypeError):
        return None


def who_knows(user_id: int, name: str) -> list[str]:
    rows = query(
        "SELECT id FROM people WHERE user_id = ? AND lower(name) = lower(?)", (user_id, name.strip())
    )
    if not rows:
        return []
    return sorted(_names(_neighbour_ids(rows[0]["id"])).values(), key=str.lower)


def ask(user_id: int, question: str) -> str:
    messages: list[dict] = [
        {"role": "system", "content": ASK_SYSTEM},
        {"role": "user", "content": question},
    ]
    for _ in range(5):
        reply = chat(messages, tools=[WHO_KNOWS_TOOL])
        calls = reply.get("tool_calls") or []
        if not calls:
            return reply.get("content") or ""
        messages.append(reply)
        for call in calls:
            args = json.loads(call["function"]["arguments"])
            result = who_knows(user_id, args.get("name", ""))
            messages.append(
                {"role": "tool", "tool_call_id": call["id"], "content": json.dumps(result)}
            )
    return ""
