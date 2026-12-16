"""The Quiz tab: start a spaced-repetition quiz, answer each question with instant AI feedback, and see results."""

def when_text(ts: float) -> str;

def score_class(score: float) -> str;

def Feedback(r: AnswerResult, kind: str) -> JsxElement;

def QuizTab(
    courseId: str, goTab: Callable[[str], None], onChange: Callable[[], None]
) -> JsxElement;
