"""The Notes tab: upload PDFs, text or photos, watch them being read, and view, retry or delete each note."""

import from "@jac/runtime" { RemoteError }

glob ACCEPT: str = ".pdf,.txt,.md,.markdown,.png,.jpg,.jpeg,.webp,.gif,text/plain,application/pdf,image/png,image/jpeg,image/webp,image/gif";

def ctype_for(name: str) -> str;

def source_icon(source: str) -> str;

def empty_steps -> dict[str, Step];

def StatusBadge(note: NoteView, step: Step | None) -> JsxElement;

def NoteRow(
    note: NoteView,
    step: Step | None,
    isOpen: bool,
    body: str,
    onProcess: any,
    onToggle: any,
    onDelete: any,
) -> JsxElement;

def NotesTab(courseId: str) -> JsxElement;
