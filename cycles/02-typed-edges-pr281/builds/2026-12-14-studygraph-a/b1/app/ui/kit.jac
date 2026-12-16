"""Small pieces every screen uses: a spinner, an error box with a retry button, an empty state, mastery colours."""

def:pub Spinner(label: str = "") -> JsxElement;

def:pub ErrorBox(message: str, onRetry: any = None, retryLabel: str = "Try again") -> JsxElement;

def:pub EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def:pub mastery_band(m: float) -> str;

def:pub mastery_color(m: float) -> str;

def:pub pct(m: float) -> str;

def:pub courses_changed;

def:pub error_text(e: any) -> str;
