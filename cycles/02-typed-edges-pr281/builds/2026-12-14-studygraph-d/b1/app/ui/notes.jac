"""The Notes tab: upload or paste notes, watch them being read, open, retry or delete them."""

import asyncio;
import from "@jac/runtime" { RemoteError }

def:pub NotesTab(course_id: str, on_change: Callable[[], Coroutine[any, any, None]]) -> JsxElement;

def:pub NoteViewer(course_id: str, note_id: str, on_close: Callable[[], None]) -> JsxElement;
