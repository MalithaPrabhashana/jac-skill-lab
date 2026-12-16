"""How each mood from 1 to 5 is named, drawn and coloured, how a day is written, and a badge for a mood."""

glob MOOD_NAMES: list[str] = ["", "Awful", "Low", "Okay", "Good", "Great"];

glob MOOD_FACES: list[str] = ["", "😣", "😕", "😐", "🙂", "😄"];

glob MOOD_COLORS: list[str] = ["", "#d4574b", "#ec8a3c", "#d9ad2b", "#73a942", "#2a9d6f"];

def mood_name(mood: int) -> str;

def mood_face(mood: int) -> str;

def mood_color(mood: int) -> str;

def two(n: int) -> str;

def iso_of(d: any) -> str;

def today_text -> str;

def pretty_day(day: str) -> str;

def MoodBadge(mood: int, big: bool = False) -> JsxElement;

def TagChip(
    tag: str, active: bool = False, onPick: Callable[[str], None] | None = None
) -> JsxElement;
