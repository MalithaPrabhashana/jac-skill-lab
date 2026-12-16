"""The sidebar: the student's courses, a field to add one, the theme switch and signing out."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def:pub course_color(index: int) -> str;

def:pub Sidebar(
    courses: list[CourseView],
    activeId: str,
    who: str,
    theme: str,
    open: bool,
    loadError: str,
    onToggleTheme: Callable[[], None],
    onSignOut: Callable[[], None],
    onChanged: Callable[[], None],
    onClose: Callable[[], None],
) -> JsxElement;
