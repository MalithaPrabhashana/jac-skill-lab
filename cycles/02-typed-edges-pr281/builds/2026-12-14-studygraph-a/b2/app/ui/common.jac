"""Small pieces every screen uses: spinners, error boxes with a retry, empty states, dates and the theme."""

def Spinner(label: str = "") -> JsxElement;

def ErrorBox(message: str, onRetry: any = None) -> JsxElement | None;

def EmptyState(title: str, text: str, icon: str = "", children: any = None) -> JsxElement;

def error_text(e: any) -> str;

def fmt_date(ts: float) -> str;

def fmt_when(ts: float) -> str;

def current_theme -> str;

def apply_theme(theme: str);

def announce_change;
