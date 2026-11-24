"""Thin chat-completions client. With no OPENAI_API_KEY it runs in demo mode and returns canned
answers, so the app works offline."""

import json
import os

import httpx

API_URL = "https://api.openai.com/v1/chat/completions"
MODEL = os.environ.get("NOTES_MODEL", "gpt-4o-mini")

DEMO_INSIGHT = {"summary": "A demo summary.", "tags": ["demo", "notes"]}
DEMO_ANSWER = "A demo answer."


def chat(messages: list[dict], tools: list[dict] | None = None, json_schema: dict | None = None) -> dict:
    """Send one chat request; returns the assistant message as a dict."""
    key = os.environ.get("OPENAI_API_KEY")
    if not key:
        if json_schema is not None:
            return {"role": "assistant", "content": json.dumps(DEMO_INSIGHT)}
        return {"role": "assistant", "content": DEMO_ANSWER}

    payload: dict = {"model": MODEL, "messages": messages}
    if tools:
        payload["tools"] = tools
    if json_schema is not None:
        payload["response_format"] = {
            "type": "json_schema",
            "json_schema": {"name": "result", "schema": json_schema},
        }
    resp = httpx.post(API_URL, json=payload, headers={"Authorization": f"Bearer {key}"}, timeout=60)
    resp.raise_for_status()
    return resp.json()["choices"][0]["message"]
