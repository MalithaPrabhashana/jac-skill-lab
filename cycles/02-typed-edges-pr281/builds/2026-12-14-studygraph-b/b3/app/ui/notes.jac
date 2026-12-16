"""The Notes tab: upload PDFs, text files, photos or pasted text, watch them being read, and manage a course's notes."""

import from "@jac/runtime" { RemoteError }

def guess_type(name: str, given: str) -> str;

def title_of(name: str) -> str;

def empty_progress -> dict[str, Progress];

def kind_icon(kind: str) -> str;

def kind_label(kind: str) -> str;

def NotesTab(courseId: str, onChanged: any) -> JsxElement;
