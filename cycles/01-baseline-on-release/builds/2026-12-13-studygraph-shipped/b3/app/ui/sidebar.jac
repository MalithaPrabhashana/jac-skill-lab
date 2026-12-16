import from "@jac/runtime" { Link, RemoteError, navigate }

def Sidebar(open: bool, current: str, onPick: Callable[[], None]) -> JsxElement;

def NewCourse(onMade: Callable[[], None]) -> JsxElement;
