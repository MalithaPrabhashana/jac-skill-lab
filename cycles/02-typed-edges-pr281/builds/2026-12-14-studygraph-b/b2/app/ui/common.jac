"""Small parts every screen shares: a spinner, an error with a retry button, an empty state and colour rules."""

def:pub Spinner(label: str = "Loading…") -> JsxElement;

def:pub ErrorBox(
    message: str, onRetry: Callable[[], None] | None = None, title: str = "Something went wrong."
) -> JsxElement;

def:pub EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def:pub mastery_color(mastery: float, reviews: int) -> str;

def:pub mastery_label(mastery: float, reviews: int) -> str;

def:pub pct(value: float) -> str;

def:pub when(ts: float) -> str;

def:pub announce(name: str);
