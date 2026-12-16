"""The sidebar: the signed-in user's courses, a form for a new course, the theme switch and logging out."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def Sidebar(
    courses: list[CourseView],
    activeId: str,
    user: str,
    theme: str,
    isOpen: bool,
    onToggleTheme: Callable[[], None],
    onSignOut: any,
    onClose: Callable[[], None],
    onChanged: Callable[[], None],
) -> JsxElement;
