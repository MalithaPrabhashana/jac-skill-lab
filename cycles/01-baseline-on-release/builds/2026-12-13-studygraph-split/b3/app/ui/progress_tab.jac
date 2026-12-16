import from "@jac/runtime" { RemoteError, Link }

def bar_path(x: float, y: float, w: float, h: float) -> str;

def short_day(d: str) -> str;

def QuizChart(days: list[DayCount]) -> JsxElement;

def MasteryRow(name: str, mastery: float, reviews: int, extra: str) -> JsxElement;

def ProgressTab(course_id: str) -> JsxElement;
