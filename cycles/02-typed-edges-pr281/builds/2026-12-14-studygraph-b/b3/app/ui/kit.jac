"""Small shared pieces of the interface: spinners, errors with retry, empty states, mastery colours and rich text."""

def pct(value: float) -> str;

def level_color(level: str) -> str;

def level_label(level: str) -> str;

def level_of(mastery: float) -> str;

def now_seconds -> float;

def ago(t: float) -> str;

def date_text(t: float) -> str;

def due_text(t: float) -> str;

def initial_theme -> str;

def error_text(err: any) -> str;

def Spinner(label: str = "", center: bool = False) -> JsxElement;

def ErrorBox(message: str, onRetry: any = None, title: str = "Something went wrong") -> JsxElement;

def Empty(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def MasteryBar(value: float) -> JsxElement;

def LevelBadge(level: str) -> JsxElement;

def inline_parts(text: str, base: str) -> list[JsxElement];

def bullet_text(line: str) -> str;

def numbered_text(line: str) -> str;

def rich_blocks(text: str) -> list[JsxElement];

def list_block(kind: str, items: list[str], k: str) -> list[JsxElement];

def RichText(text: str) -> JsxElement;
