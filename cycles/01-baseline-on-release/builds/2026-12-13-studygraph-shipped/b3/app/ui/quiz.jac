import from "@jac/runtime" { Link, RemoteError }

def QuizTab(
    course_id: str, version: int, onChange: Callable[[], Coroutine[any, any, None]]
) -> JsxElement;

def Asking(
    course_id: str,
    quiz: QuizCard,
    at: int,
    onGraded: Callable[[QuizCard], None],
    onNext: Callable[[], None],
    onEnd: Callable[[], Coroutine[any, any, None]],
    onSaved: Callable[[], Coroutine[any, any, None]],
) -> JsxElement;

def Marked(q: QuestionCard) -> JsxElement;

def Results(
    quiz: QuizCard, course_id: str, onDone: Callable[[], Coroutine[any, any, None]]
) -> JsxElement;
