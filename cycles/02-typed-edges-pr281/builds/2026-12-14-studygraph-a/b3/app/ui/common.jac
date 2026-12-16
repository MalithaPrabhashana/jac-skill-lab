"""Small parts every screen uses: a spinner, an empty state, an error with a retry button, and page events."""

def:pub Spinner(label: str = "") -> JsxElement;

def:pub EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def:pub ErrorBox(
    message: str, onRetry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement;

def emit(name: str);

def timeago(iso: str) -> str;
