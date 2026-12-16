"""The Notes tab: upload PDFs, text or photos into a course, watch each one being read, and open or delete notes."""

import from "@jac/runtime" { RemoteError }

def NotesTab(courseId: str, onChange: Callable[[], None]) -> JsxElement;
