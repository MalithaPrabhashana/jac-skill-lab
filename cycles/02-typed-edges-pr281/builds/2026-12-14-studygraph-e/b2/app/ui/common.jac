"""Small pieces every screen shares: a spinner, an error box with a retry button, an empty state and time labels."""

def:pub Spinner(label: str = "Loading…") -> JsxElement;

def:pub ErrorBox(message: str, onRetry: Callable[[], any] | None = None) -> JsxElement;

def:pub EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def:pub ago(t: float) -> str;

def:pub message_of(e: any) -> str;

def:pub count(n: int, word: str) -> str;
