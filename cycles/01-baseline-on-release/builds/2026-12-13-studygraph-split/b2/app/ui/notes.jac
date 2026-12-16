import asyncio;

glob TYPES: dict[str, str] = {
    "pdf": "application/pdf",
    "txt": "text/plain",
    "text": "text/plain",
    "md": "text/markdown",
    "markdown": "text/markdown",
    "png": "image/png",
    "jpg": "image/jpeg",
    "jpeg": "image/jpeg",
    "webp": "image/webp",
    "gif": "image/gif",
};

glob RUNNING: set[str] = set(),
     LIVE: dict[str, Progress] = {},
     VERSION: int = 0;

def bump -> int;

def ctype_for(name: str, given: str) -> str;

def title_for(name: str) -> str;

def size_text(n: int) -> str;

def kind_label(kind: str) -> str;

def kind_icon(kind: str) -> str;

def NoteCard(
    note: NoteInfo,
    live: Progress | None,
    onView: any,
    onRetry: Callable[[str], Coroutine[any, any, None]],
    onDelete: any,
) -> JsxElement;

def NoteViewer(courseId: str, noteId: str, onClose: any) -> JsxElement;

def NotesTab(courseId: str, onChanged: Callable[[], Coroutine[any, any, None]]) -> JsxElement;
