"""The Notes tab: uploading PDFs, text and photos of notes, watching each be processed, and reading or removing them."""

import from "@jac/runtime" { RemoteError }

glob ACCEPT: str = ".pdf,.txt,.md,.markdown,.png,.jpg,.jpeg,.webp,.gif,application/pdf,text/plain,text/markdown,image/png,image/jpeg,image/webp,image/gif";

def:pub ctype_for(name: str, given: str) -> str;

def:pub title_for(name: str) -> str;

def:pub kind_icon(kind: str) -> str;

def:pub when(iso: str) -> str;

def:pub NoteRow(courseId: str, note: NoteView, onChanged: any, onOpen: any) -> JsxElement;

def:pub NoteReader(courseId: str, noteId: str, onClose: any) -> JsxElement;

def:pub NotesTab(courseId: str) -> JsxElement;
