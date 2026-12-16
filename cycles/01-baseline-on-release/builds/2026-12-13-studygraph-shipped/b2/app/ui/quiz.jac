import from "@jac/runtime" { Link, RemoteError }

def QuizTab(course: str) -> JsxElement;

def QuizRun(
    course: str, first: QuizView, on_leave: Callable[[], Coroutine[any, any, None]]
) -> JsxElement;

def Verdict(x: QuestionView) -> JsxElement;

def Results(
    course: str, quiz: QuizView, on_leave: Callable[[], Coroutine[any, any, None]]
) -> JsxElement;
