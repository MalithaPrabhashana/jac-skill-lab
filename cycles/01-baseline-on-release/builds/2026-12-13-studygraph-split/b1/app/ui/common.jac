def Spinner(label: str = "Loading…", big: bool = False) -> JsxElement;

def ErrorBox(message: str, onRetry: any = None, title: str = "Something went wrong") -> JsxElement;

def EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def mastery_tone(m: float, reviews: int) -> str;

def mastery_color(m: float, reviews: int) -> str;

def mastery_label(m: float, reviews: int) -> str;

def pct(m: float) -> str;

def short_date(iso: str) -> str;

def date_time(iso: str) -> str;

def notify_courses;

def Meter(value: float, color: str) -> JsxElement;
