"""The Notes tab: uploading files or pasting text, the progress of reading them, and the list of a course's notes."""

glob ACCEPT: str = ".pdf,.txt,.md,.markdown,.png,.jpg,.jpeg,.webp,.gif,application/pdf,text/plain,text/markdown,image/png,image/jpeg,image/webp,image/gif";

def ctype_for(name: str, given: str) -> str;

def title_from(name: str) -> str;

def kind_icon(kind: str) -> str;

def:pub NotesTab(course_id: str, onChanged: Callable[[], any]) -> JsxElement;
