import from "@jac/runtime" { Link, RemoteError }

def zone -> int;

def short_day(day: int) -> str;

def:pub StreakBadge(days: int) -> JsxElement;

def:pub ProgressTab(course_id: str) -> JsxElement;

def:pub Tile(label: str, value: str, note: str) -> JsxElement;

def:pub WeeklySummary(course_id: str, saved: SummaryView | None, quizzes: int) -> JsxElement;

def:pub QuizChart(days: list[QuizDay]) -> JsxElement;

def:pub MasterySplit(concepts: list[ConceptProgress]) -> JsxElement;
