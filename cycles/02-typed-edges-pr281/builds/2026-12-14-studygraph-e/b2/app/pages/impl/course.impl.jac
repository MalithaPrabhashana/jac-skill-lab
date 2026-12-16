impl page(*rest: str) -> JsxPage {
    has version: int = 0;

    course_id = rest[0] if len(rest) > 0 else "";
    tab = rest[1] if len(rest) > 1 else "notes";

    return <Shell active={course_id} version={version}>
        <CourseScreen
            key={course_id}
            course_id={course_id}
            tab={tab}
            onChanged={lambda { version = version + 1; }}
        />
    </Shell>;
}
