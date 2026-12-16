import asyncio;
import from "@jac/runtime" { RemoteError }

glob ACCEPT: str = ".pdf,.txt,.md,.markdown,.png,.jpg,.jpeg,.webp,.gif,application/pdf,text/plain,text/markdown,image/png,image/jpeg,image/webp,image/gif";

def guess_type(name: str, given: str) -> str;

def title_of(name: str) -> str;

def kind_icon(kind: str) -> str;

def size_text(n: int) -> str;

def NoteViewer(note: NoteText, onClose: any) -> JsxElement;

def:pub NotesTab(course_id: str) -> JsxElement;
