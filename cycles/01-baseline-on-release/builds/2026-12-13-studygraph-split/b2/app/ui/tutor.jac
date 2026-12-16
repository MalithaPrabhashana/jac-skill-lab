import asyncio;

def cite_label(label: str, sources: list[NoteRef]) -> str;

def inline(text: str, sources: list[NoteRef]) -> list[any];

def is_item(line: str) -> bool;

def item_text(line: str) -> str;

def Rich(text: str, sources: list[NoteRef]) -> JsxElement;

def TutorTab(courseId: str, courseName: str) -> JsxElement;
