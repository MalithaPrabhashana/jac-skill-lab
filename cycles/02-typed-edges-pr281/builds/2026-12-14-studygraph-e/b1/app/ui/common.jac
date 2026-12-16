"""Small pieces every screen shares: loading spinners, empty states, error boxes with retry, and mastery colours."""

def Spinner(label: str = "Loading...") -> JsxElement;

def EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def ErrorBox(message: str, onRetry: any = None, retryLabel: str = "Try again") -> JsxElement | None;

def ProgressBar(percent: int) -> JsxElement;

def mastery_band(mastery: float, reviews: int) -> str;

def band_color(band: str) -> str;

def band_label(band: str) -> str;

def percent(x: float) -> str;

def error_text(e: any) -> str;
