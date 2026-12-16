import from "@jac/runtime" { RemoteError }

def:pub NoteReader(
    course_id: str, note_id: str, title: str, onClose: Callable[[], any]
) -> JsxElement;
