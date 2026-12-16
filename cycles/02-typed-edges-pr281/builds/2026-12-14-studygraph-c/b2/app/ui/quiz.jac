"""The Quiz tab: start a quiz on due concepts, answer and get graded one question at a time, and see the results."""

import from "@jac/runtime" { RemoteError }

def ReviewList(items: list[ConceptInfo]) -> JsxElement;

def QuizTab(courseId: str, onGo: any, onChanged: any) -> JsxElement;
