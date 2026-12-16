import asyncio;
import from "@jac/runtime" { Link }

glob LETTERS: list[str] = ["A", "B", "C", "D", "E", "F"];

def with_question(q: QuizInfo, item: QuizQuestion) -> QuizInfo;

def first_open(q: QuizInfo) -> int;

def tone(score: float) -> str;

def ScoreRing(score: float) -> JsxElement;

def Feedback(q: QuizQuestion) -> JsxElement;

def Results(courseId: str, res: QuizResults, onAgain: any, onHome: any) -> JsxElement;

def QuizTab(courseId: str, onChanged: Callable[[], Coroutine[any, any, None]]) -> JsxElement;
