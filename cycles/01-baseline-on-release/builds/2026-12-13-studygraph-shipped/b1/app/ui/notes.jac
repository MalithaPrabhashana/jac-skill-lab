import asyncio;
import from "@jac/runtime" { RemoteError }

glob TYPES: dict[str, str] = {
         "pdf": "application/pdf",
         "txt": "text/plain",
         "md": "text/markdown",
         "png": "image/png",
         "jpg": "image/jpeg",
         "jpeg": "image/jpeg",
         "webp": "image/webp",
         "gif": "image/gif",
     },
     STAGES: dict[str, str] = {
         "WAITING": "Waiting for its turn",
         "READING": "Reading the file",
         "EXTRACTING": "Finding concepts",
         "LINKING": "Linking concepts",
     };

obj Upload {
    has key: int,
        name: str,
        error: str = "";
}

def settled(note: NoteCard) -> bool;

def:pub NotesTab(course_id: str) -> JsxElement;

def:pub NoteRow(
    note: NoteCard,
    onOpen: Callable[[], any],
    onRetry: Callable[[], any],
    onDelete: Callable[[], any],
) -> JsxElement;
