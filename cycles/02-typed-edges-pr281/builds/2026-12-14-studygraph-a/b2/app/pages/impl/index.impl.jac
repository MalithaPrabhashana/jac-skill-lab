impl page -> JsxPage {
    has state: str = "checking";
    has error: str = "";

    async def check {
        error = "";
        try {
            if not await signed_in() {
                state = "out";
                return;
            }
            courses: list[CourseInfo] = await list_courses();
            last = localStorage.getItem("studygraph-last-course");
            for c in courses {
                if c.id == last {
                    navigate(f"/course/{c.id}/notes");
                    return;
                }
            }
            if len(courses) > 0 {
                navigate(f"/course/{courses[0].id}/notes");
                return;
            }
            state = "in";
        } except RemoteError as e {
            error = error_text(e);
            state = "error";
        }
    }

    async can with entry {
        apply_theme(current_theme());
        await check();
    }

    if state == "checking" {
        return <div className="center fill"><Spinner label="Loading StudyGraph" /></div>;
    }
    if state == "error" {
        return <div className="center fill"><ErrorBox message={error} onRetry={check} /></div>;
    }
    if state == "out" {
        return <AuthForm onDone={check} />;
    }
    return <Shell activeId="" activeTab="">
        <EmptyState
            icon="📚"
            title="Create your first course"
            text="Courses keep their own notes, concept map, quizzes and tutor chat. Use the + next to Courses in the sidebar, for example “Biology 101”."
        />
    </Shell>;
}
