import from "@jac/runtime" { RemoteError }

def ProgressTab(course_id: str, version: int) -> JsxElement;

def WeekPanel(course_id: str, first: WeekCard | None) -> JsxElement;

def day_name(day: int) -> str;

def DayChart(days: list[DayBar]) -> JsxElement;

def column(x: int, tall: float) -> str;
