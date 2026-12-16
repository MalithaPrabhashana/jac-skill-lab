"""The Notes tab: uploading files or pasted text into a course, watching them processed, and reading them."""

import from "@jac/runtime" { RemoteError }

glob ACCEPTED: str = ".pdf,.txt,.md,.png,.jpg,.jpeg,.webp,.gif,application/pdf,text/plain,text/markdown,image/png,image/jpeg,image/webp,image/gif";

def title_from(filename: str) -> str;

def ctype_for(name: str, given: str) -> str;

def StatusBadge(status: str) -> JsxElement;

def NotesTab(courseId: str) -> JsxElement;
