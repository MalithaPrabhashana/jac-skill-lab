import from "@jac/runtime" { Link, navigate, RemoteError }

glob COURSE_COLORS: list[str] = [
    "#4f5bd5",
    "#e0474c",
    "#2f9e66",
    "#e6a017",
    "#9b51e0",
    "#1aa3c4",
    "#d6458f",
    "#6b8e23",
];

def course_color(i: int) -> str;

def Sidebar(
    courses: list[CourseInfo],
    current: str,
    user: str,
    dark: bool,
    open: bool,
    loading: bool,
    onToggleTheme: any,
    onLogout: any,
    onClose: any,
) -> JsxElement;
