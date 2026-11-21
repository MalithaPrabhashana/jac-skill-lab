"""The two model-backed features: a note's insight, and questions answered from the notes."""

import json
from typing import Optional

from pydantic import BaseModel, Field, ValidationError

from db import query
from llm import chat
from store import _note_row


class Insight(BaseModel):
    summary: str
    tags: list[str] = Field(description="Up to three lowercase tags.")


INSIGHT_SYSTEM = "Summarize one note and suggest tags. Reply with JSON only."
ASK_SYSTEM = "Answer a question about the user's notes."

FIND_NOTES_TOOL = {
    "type": "function",
    "function": {
        "name": "find_notes",
        "description": "Find the titles of the user's notes whose title or body contains a word.",
        "parameters": {
            "type": "object",
            "properties": {"word": {"type": "string"}},
            "required": ["word"],
        },
    },
}


def note_insight(user_id: int, note_id: str) -> Optional[Insight]:
    row = _note_row(user_id, note_id)
    if row is None:
        return None
    messages = [
        {"role": "system", "content": INSIGHT_SYSTEM},
        {"role": "user", "content": f"Title: {row['title']}\n\nBody:\n{row['body']}"},
    ]
    reply = chat(messages, json_schema=Insight.model_json_schema())
    try:
        return Insight(**json.loads(reply["content"]))
    except (json.JSONDecodeError, ValidationError, TypeError):
        return None


def find_notes(user_id: int, word: str) -> list[str]:
    w = word.lower()
    rows = query("SELECT title, body FROM notes WHERE user_id = ?", (user_id,))
    return sorted(r["title"] for r in rows if w in r["title"].lower() or w in r["body"].lower())


def ask(user_id: int, question: str) -> str:
    messages: list[dict] = [
        {"role": "system", "content": ASK_SYSTEM},
        {"role": "user", "content": question},
    ]
    for _ in range(5):
        reply = chat(messages, tools=[FIND_NOTES_TOOL])
        calls = reply.get("tool_calls") or []
        if not calls:
            return reply.get("content") or ""
        messages.append(reply)
        for call in calls:
            args = json.loads(call["function"]["arguments"])
            result = find_notes(user_id, args.get("word", ""))
            messages.append(
                {"role": "tool", "tool_call_id": call["id"], "content": json.dumps(result)}
            )
    return ""
