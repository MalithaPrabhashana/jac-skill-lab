import from "@jac/runtime" { Link, RemoteError }

obj Seg {
    has label: str,
        count: int,
        color: str;
}

glob CW: float = 520.0,
     CH: float = 180.0,
     PL: float = 44.0,
     PR: float = 8.0,
     PT: float = 10.0,
     PB: float = 26.0;

def day_label(day: str) -> str;

def QuizBars(days: list[DayStat]) -> JsxElement;

def ScoreLine(days: list[DayStat]) -> JsxElement;

def MasteryRow(name: str, mastery: float, reviews: int, sub: str = "") -> JsxElement;

def:pub ProgressTab(course_id: str) -> JsxElement;
