"""The Notes tab: upload files or paste text, watch each note being processed, read, retry or delete notes."""

def ctype_for(name: str, given: str) -> str;

def stem(name: str) -> str;

def kind_icon(kind: str) -> str;

def NotesTab(courseId: str) -> JsxElement;
