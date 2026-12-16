import from "@jac/runtime" { RemoteError }

glob TYPES: dict[str, str] = {
         "pdf": "application/pdf",
         "txt": "text/plain",
         "md": "text/markdown",
         "markdown": "text/markdown",
         "png": "image/png",
         "jpg": "image/jpeg",
         "jpeg": "image/jpeg",
         "webp": "image/webp",
         "gif": "image/gif",
     },
     LARGEST: int = 20000000;

obj Pick {
    has title: str,
        file: File;
}

obj Desk {
    has notes: list[NoteCard] | None,
        steps: dict[str, Progress],
        sending: str,
        problems: list[str],
        load_problem: str,
        load: Callable[[], Coroutine[any, any, None]],
        add: Callable[[list[Pick], list[str]], Coroutine[any, any, None]],
        retry: Callable[[str], Coroutine[any, any, None]],
        drop: Callable[[str], Coroutine[any, any, None]];
}

def use_desk(course_id: str, onChange: Callable[[], Coroutine[any, any, None]]) -> Desk;

def NotesTab(desk: Desk, onOpen: Callable[[str], None]) -> JsxElement;

def NoteRow(
    note: NoteCard,
    step: Progress | None,
    onOpen: Callable[[], None],
    onRetry: Callable[[], any],
    onDrop: Callable[[], None],
) -> JsxElement;

def PasteSheet(onAdd: Callable[[Pick], any], onClose: Callable[[], None]) -> JsxElement;

def NoteSheet(course_id: str, note_id: str, onClose: Callable[[], None]) -> JsxElement;
