import from "@jac/runtime" { RemoteError, navigate }

def:pub NewCourse -> JsxElement;

def:pub CourseTitle(course: CourseCard, onRenamed: Callable[[CourseCard], None]) -> JsxElement;
