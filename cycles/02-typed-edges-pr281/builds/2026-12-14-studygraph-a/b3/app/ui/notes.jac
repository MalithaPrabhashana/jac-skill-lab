"""The Notes tab: uploading PDFs, text and photos into a course, and watching each one being read."""

import asyncio;
import from "@jac/runtime" { RemoteError }

def kinds -> list[str];

def ctype_for(name: str, given: str) -> str;

def title_for(name: str) -> str;

def kind_icon(kind: str) -> str;

def status_label(n: NoteView) -> str;

def failed_note(n: NoteView, why: str) -> NoteView;

def:pub NotesTab(courseId: str) -> JsxElement;
