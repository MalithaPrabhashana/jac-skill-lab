"""Small pieces every page uses: a spinner, an error box with retry, empty states, dates and the theme."""

def Spinner(label: str = "") -> JsxElement;

def ErrorBox(message: str, onRetry: any = None, retryLabel: str = "Try again") -> JsxElement;

def EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def error_text(e: any) -> str;

def when(ts: float) -> str;

def courses_changed;

def apply_theme(theme: str);

def start_theme -> str;

def toggle_theme(current: str) -> str;

def band(mastery: float, reviews: int) -> str;

def band_color(mastery: float, reviews: int) -> str;

def band_tone(mastery: float, reviews: int) -> str;

def band_label(mastery: float, reviews: int) -> str;

def due_text(ts: float) -> str;
