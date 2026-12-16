"""The sidebar: the student's courses, a form to add one, the theme switch and logging out."""

def Sidebar(
    courses: list[CourseInfo],
    selected: str,
    user: str,
    theme: str,
    is_open: bool,
    on_select: Callable[[str], None],
    on_create: Callable[[str], None],
    on_theme: Callable[[], None],
    on_logout: Callable[[], None],
    creating: bool = False,
) -> JsxElement;
