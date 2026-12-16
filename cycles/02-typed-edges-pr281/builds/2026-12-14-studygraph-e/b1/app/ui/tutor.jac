"""The Tutor tab: a chat that answers from the student's own notes, streamed as it is written, with citations."""

import from "@jac/runtime" { Link, RemoteError }

def inline_parts(text: str) -> list[any];

def is_bullet(line: str) -> bool;

def is_numbered(line: str) -> bool;

def render_md(text: str) -> list[any];

def Bubble(turn: ChatTurnView, courseId: str) -> JsxElement;

def TutorTab(courseId: str) -> JsxElement;
