"""Pieces every screen shares: loading, error and empty states, mastery colours, dates and the theme switch."""

def Spinner(label: str = "", big: bool = False, center: bool = False) -> JsxElement;

def ErrorBox(message: str, onRetry: any = None, title: str = "Something went wrong") -> JsxElement;

def EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def mastery_level(mastery: float, reviews: int) -> str;

def level_color(level: str) -> str;

def level_label(level: str) -> str;

def level_badge(level: str) -> str;

def pct(x: float) -> str;

def nice_date(stamp: str) -> str;

def saved_theme -> str;

def apply_theme(mode: str);

def ThemeToggle -> JsxElement;
