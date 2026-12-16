def Spinner(label: str = "Loading...") -> JsxElement;

def ErrorBox(
    message: str,
    retry: Callable[[], Coroutine[any, any, None]] | None = None,
    label: str = "Try again",
) -> JsxElement;

def EmptyState(icon: str, title: str, text: str, children: any = None) -> JsxElement;

def ProgressBar(percent: int) -> JsxElement;

def mastery_level(mastery: float, reviews: int) -> str;

def mastery_color(level: str) -> str;

def pct(x: float) -> str;

def emit_courses_changed;
