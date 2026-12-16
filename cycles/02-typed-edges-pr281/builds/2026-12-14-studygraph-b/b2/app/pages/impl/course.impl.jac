impl page(*rest: str) -> JsxPage {
    courseId = rest[0] if len(rest) > 0 else "";
    tab = rest[1] if len(rest) > 1 else "notes";
    return <CourseScreen key={courseId} courseId={courseId} tab={tab} />;
}
