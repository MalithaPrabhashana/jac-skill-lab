import from "@jac/runtime" { RemoteError, Link }

def first_open(q: QuizView) -> int;

def score_class(score: float) -> str;

def nice_date(d: str) -> str;

def QuizTab(course_id: str) -> JsxElement;

def ResultsView(
    result: QuizResult, course_id: str, back: Callable[[], Coroutine[any, any, None]]
) -> JsxElement;
