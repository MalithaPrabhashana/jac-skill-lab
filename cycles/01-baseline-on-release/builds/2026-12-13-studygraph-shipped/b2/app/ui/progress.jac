import from "@jac/runtime" { Link, RemoteError }

def ProgressTab(course: str) -> JsxElement;

def Meter(name: str, mastery: float, note: str = "") -> JsxElement;

def Week(course: str, first: SummaryView | None) -> JsxElement;

def Points(title: str, points: list[str], none: str) -> JsxElement;

def short_day(start: float) -> str;

def QuizChart(days: list[DayView]) -> JsxElement;

def bar_path(x: float, height: float) -> str;
