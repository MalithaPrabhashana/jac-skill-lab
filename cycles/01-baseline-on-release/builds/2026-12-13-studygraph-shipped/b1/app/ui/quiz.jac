import asyncio;
import from "@jac/runtime" { Link, RemoteError }

def:pub QuizTab(course_id: str) -> JsxElement;

def first_open(quiz: QuizView) -> int;

def:pub QuizPlay(
    course_id: str,
    quiz: QuizView,
    onFinished: Callable[[QuizView], None],
    onLeft: Callable[[], Coroutine[any, any, None]],
) -> JsxElement;

def:pub Feedback(question: QuestionView) -> JsxElement;

def:pub QuizResults(
    course_id: str, quiz: QuizView, onDone: Callable[[], Coroutine[any, any, None]]
) -> JsxElement;
