"""The Tutor tab: a chat that streams answers grounded in the course's notes, with the notes each answer cites."""

glob STARTERS: list[str] = [
    "Summarize the key ideas of my notes",
    "What should I understand first?",
    "Explain the hardest concept simply",
];

def pieces_of(text: str) -> list[list[str]];

def Rich(text: str) -> JsxElement;

def:pub TutorTab(course_id: str) -> JsxElement;
