"""The Notes tab: upload PDFs, text and images, follow their processing, and read what was extracted."""

import asyncio;

import from "@jac/runtime" { RemoteError }

obj Job {
    has key: str,
        label: str,
        pct: int = 0,
        message: str = "",
        error: str = "",
        note_id: str = "",
        finished: bool = False;
}

def guess_type(name: str, given: str) -> str;

def kind_icon(kind: str) -> str;

def status_label(n: NoteInfo) -> str;

def NotesTab(course: CourseInfo, on_changed: Callable[[], None]) -> JsxElement;
