"""Small shared pieces of the interface: loading, error and empty states, the theme, and mastery colors."""

def Spinner(label: str = "Loading…") -> JsxElement;

def ErrorBox(message: str, onRetry: any = None) -> JsxElement | None;

def EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def error_text(e: any) -> str;

def mastery_level(mastery: float, reviews: int) -> str;

def level_label(level: str) -> str;

def current_theme -> str;

def apply_theme(theme: str);

def percent(x: float) -> str;
