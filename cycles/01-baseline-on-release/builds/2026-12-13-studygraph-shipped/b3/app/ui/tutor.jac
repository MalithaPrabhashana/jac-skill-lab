import from "@jac/runtime" { RemoteError }

def TutorTab(course_id: str, readable: bool, onOpen: Callable[[str], None]) -> JsxElement;

def Answer(text: str, cites: list[Cite], onOpen: Callable[[str], None]) -> JsxElement;

def Rich(text: str, cites: list[Cite], onOpen: Callable[[str], None]) -> JsxElement;
