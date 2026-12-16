"""Small parts every screen uses: loading, error and empty states, meters, a modal, and formatting.

`ErrorBox` always offers a retry when it is given one, which is how every AI action's failure
is shown."""

def:pub Spinner(big: bool = False) -> JsxElement;

def:pub Loading(text: str = "Loading…") -> JsxElement;

def:pub ErrorBox(
    message: str, on_retry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement;

def:pub EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def:pub Meter(value: float, level: str = "") -> JsxElement;

def:pub LevelPill(level: str, mastery: float) -> JsxElement;

def:pub Modal(
    title: str, on_close: Callable[[], None], children: any = None, narrow: bool = False
) -> JsxElement;

def:pub pct(value: float) -> str;

def:pub level_of(mastery: float) -> str;

def:pub fmt_date(ts: float) -> str;

def:pub fmt_ago(ts: float) -> str;

def:pub fmt_due(ts: float) -> str;

def:pub courses_changed;

def:pub plural(n: int, word: str) -> str;
