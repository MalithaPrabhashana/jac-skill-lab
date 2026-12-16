"""The frame around a signed-in student's screens: the sidebar of courses, making a course, theme and logging out."""

import from "@jac/runtime" { Link, RemoteError, navigate, sign_out, signed_in_as }

def NewCourseForm(onMade: any = None, autoFocus: bool = False) -> JsxElement;

def Shell(current: str, children: any, refresh: int = 0) -> JsxElement;
