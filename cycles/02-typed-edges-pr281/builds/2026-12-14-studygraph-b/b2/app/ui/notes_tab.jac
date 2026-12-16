"""The Notes tab: uploading or pasting notes, watching them being read, and opening, retrying or deleting them."""

import asyncio;
import from "@jac/runtime" { RemoteError }

def:pub note_icon(kind: str) -> str;

def:pub title_of(filename: str) -> str;

def:pub kind_of(filename: str, ctype: str) -> str;

def:pub NotesTab(courseId: str) -> JsxElement;
