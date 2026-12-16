"""The Quiz tab: start a quiz of due concepts, answer one question at a time with feedback, and see the results."""

import from "@jac/runtime" { Link, RemoteError }

def:pub QuizTab(course_id: str, on_change: Callable[[], Coroutine[any, any, None]]) -> JsxElement;

def:pub QuizResults(
    course_id: str, quiz: QuizView, on_again: Callable[[], Coroutine[any, any, None]]
) -> JsxElement;
