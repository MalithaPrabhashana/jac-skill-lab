"""How a mood from 1 to 5 is named and shown, and the row of buttons that picks one."""

glob FACES: list[str] = ["", "😞", "🙁", "😐", "🙂", "😄"],
     WORDS: list[str] = ["", "Awful", "Low", "Okay", "Good", "Great"];

def mood_face(mood: int) -> str;

def mood_word(mood: int) -> str;

def MoodBadge(mood: int) -> JsxElement;

def MoodPicker(value: int, onPick: Callable[[int], None]) -> JsxElement;
