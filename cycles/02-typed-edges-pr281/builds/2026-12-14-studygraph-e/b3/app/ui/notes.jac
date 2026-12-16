"""The Notes tab: uploading PDFs, text and pasted notes, following their processing, and reading or deleting them."""

import from "@jac/runtime" { Link, RemoteError }

glob ACCEPTED: str = ".pdf,.txt,.md,.markdown,.png,.jpg,.jpeg,.webp,.gif,application/pdf,text/plain,text/markdown,image/png,image/jpeg,image/webp,image/gif";

def type_for(name: str, given: str) -> str;

def strip_ext(name: str) -> str;

def note_icon(kind: str) -> str;

def NoteStatus(note: NoteInfo, step: Step | None, onRun: any) -> JsxElement;

def NotesTab(course_id: str, onChanged: any) -> JsxElement;
