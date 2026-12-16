"""Small pieces every tab uses: a spinner, an error with a retry, an empty state, and mastery colours and dates."""

def Spinner(label: str = "Loading...") -> JsxElement;

def ErrorBox(message: str, on_retry: Callable[[], None] | None = None) -> JsxElement;

def Empty(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def mastery_color(m: float, reviews: int) -> str;

def mastery_band(m: float, reviews: int) -> str;

def pct(m: float) -> str;

def fmt_date(ts: float) -> str;

def fmt_when(ts: float) -> str;

def fmt_due(ts: float) -> str;

def error_text(e: any) -> str;
