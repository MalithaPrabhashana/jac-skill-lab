"""A course: its header with rename and delete, and the tabs for notes, the concept map, quizzes, the tutor and progress."""

import from "@jac/runtime" { navigate }

def:pub page(*rest: str) -> JsxPage;
