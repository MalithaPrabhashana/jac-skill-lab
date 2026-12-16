"""A course: its name and numbers, renaming and deleting it, and the tabs Notes, Concept Map, Quiz, Tutor, Progress."""

import asyncio;
import from "@jac/runtime" { Link, RemoteError, navigate }

def:pub CourseScreen(courseId: str, tab: str) -> JsxElement;
