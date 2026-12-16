import from "@jac/runtime" { Link, RemoteError }

glob LETTERS: list[str] = ["A", "B", "C", "D", "E", "F"];

def score_tone(s: float) -> str;

def ResultsView(result: QuizResult, course_id: str, onDone: any) -> JsxElement;

def:pub QuizTab(course_id: str) -> JsxElement;

def gr_answer(g: GradeResult) -> str;
