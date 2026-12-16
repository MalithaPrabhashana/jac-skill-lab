import from "@jac/runtime" { RemoteError }

def note_icon(kind: str) -> str;

def title_from(filename: str) -> str;

def type_for(filename: str, given: str) -> str;

def StatusBadge(status: str) -> JsxElement;

def NotesTab(course_id: str) -> JsxElement;
