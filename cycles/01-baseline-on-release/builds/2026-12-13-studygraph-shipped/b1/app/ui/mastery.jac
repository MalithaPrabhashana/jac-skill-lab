glob LEVELS: dict[str, str] = {"WEAK": "Weak", "LEARNING": "Learning", "STRONG": "Strong"},
     DIFFICULTIES: dict[str, str] = {"EASY": "Easy", "MEDIUM": "Medium", "HARD": "Hard"};

def level_class(mastery: float) -> str;

def level_word(mastery: float) -> str;

def due_word(due: float) -> str;

def:pub MasteryBar(mastery: float, label: str = "Mastery") -> JsxElement;
