"""The Quiz tab: start or resume a spaced-repetition quiz, answer and get graded, then see what to review next."""

import asyncio;
import from "@jac/runtime" { RemoteError, navigate }

glob LETTERS: str = "ABCDEFGH";

def score_class(score: float) -> str;

def score_word(score: float) -> str;

def ScoreRing(score: float) -> JsxElement;

def QuizTab(courseId: str, onChanged: any) -> JsxElement;
