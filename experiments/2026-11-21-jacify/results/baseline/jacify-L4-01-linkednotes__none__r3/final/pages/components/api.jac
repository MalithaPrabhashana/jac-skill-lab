"""Typed client calls to the `store` and `ai` function endpoints.

Each wraps `__jacCallFunction`, which attaches the signed-in user's bearer
token automatically, so the server resolves every call to that user's own
notes.
"""

import from "@jac/runtime" { __jacCallFunction }

async def:pub add_note(title: str, body: str) -> any {
    return await __jacCallFunction("add_note", {"title": title, "body": body});
}

async def:pub list_notes -> any {
    return await __jacCallFunction("list_notes", {});
}

async def:pub get_note(note_id: str) -> any {
    return await __jacCallFunction("get_note", {"note_id": note_id});
}

async def:pub delete_note(note_id: str) -> any {
    return await __jacCallFunction("delete_note", {"note_id": note_id});
}

async def:pub link_notes(from_id: str, to_id: str) -> any {
    return await __jacCallFunction("link", {"from_id": from_id, "to_id": to_id});
}

async def:pub related(note_id: str, depth: int) -> any {
    return await __jacCallFunction("related", {"note_id": note_id, "depth": depth});
}

async def:pub note_insight(note_id: str) -> any {
    return await __jacCallFunction("note_insight", {"note_id": note_id});
}

async def:pub ask(question: str) -> any {
    return await __jacCallFunction("ask", {"question": question});
}
