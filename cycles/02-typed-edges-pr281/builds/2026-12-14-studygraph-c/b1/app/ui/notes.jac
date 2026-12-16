"""The Notes tab: upload PDFs, text or photos, watch them being processed, and read or remove each note."""

import from "@jac/runtime" { RemoteError }

glob ACCEPTED: str = ".pdf,.txt,.md,.markdown,.png,.jpg,.jpeg,.webp,.gif";

def file_type(name: str, given: str) -> str;
def kind_icon(kind: str) -> str;
def status_label(status: str) -> str;
def no_jobs -> dict[str, Progress];
def NoteViewer(note_id: str, on_close: any) -> JsxElement;
def NotesTab(course_id: str, on_changed: any) -> JsxElement;
