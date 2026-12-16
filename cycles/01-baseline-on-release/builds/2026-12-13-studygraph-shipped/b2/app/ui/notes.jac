import asyncio;
import from "@jac/runtime" { RemoteError }

glob KINDS: dict[str, str] = {
    "pdf": "application/pdf",
    "txt": "text/plain",
    "md": "text/markdown",
    "markdown": "text/markdown",
    "png": "image/png",
    "jpg": "image/jpeg",
    "jpeg": "image/jpeg",
    "webp": "image/webp",
    "gif": "image/gif",
};

glob MOST_BYTES: int = 20000000;

def NotesTab(course: str) -> JsxElement;

def NoteRow(note: NoteView, on_open: any, on_retry: any, on_delete: any) -> JsxElement;

def WriteNote(
    course: str, on_close: Callable[[], None], on_added: Callable[[], Coroutine[any, any, None]]
) -> JsxElement;

def NoteDialog(course: str, id: str, on_close: Callable[[], None]) -> JsxElement;
