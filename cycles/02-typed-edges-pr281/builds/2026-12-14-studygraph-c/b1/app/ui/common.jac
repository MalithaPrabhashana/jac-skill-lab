"""Small pieces every screen uses: a spinner, an error box with a retry button, empty states and formatting helpers."""

def Spinner(label: str = "Loading…") -> JsxElement;
def ErrorBox(message: str, on_retry: any = None, retry_label: str = "Try again") -> JsxElement;
def EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement;
def ProgressBar(percent: int, label: str = "") -> JsxElement;
def mastery_band(m: float, reviews: int) -> str;
def mastery_label(m: float, reviews: int) -> str;
def pct(m: float) -> str;
def when(ts: float) -> str;
def error_text(e: any) -> str;
