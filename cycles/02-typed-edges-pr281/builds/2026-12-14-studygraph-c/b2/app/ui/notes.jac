"""The Notes tab: upload PDFs, text files and photos or paste text, watch them being read, and manage a course's notes."""

import from "@jac/runtime" { RemoteError }

glob ACCEPT: str = ".pdf,.txt,.md,.markdown,.png,.jpg,.jpeg,.webp,.gif,application/pdf,text/plain,text/markdown,image/png,image/jpeg,image/webp,image/gif";

def type_of(name: str, given: str) -> str;

def title_of(name: str) -> str;

def kind_icon(kind: str) -> str;

def NoteViewer(courseId: str, noteId: str, onClose: any) -> JsxElement;

def NotesTab(courseId: str, onChanged: any, onGo: any) -> JsxElement;
