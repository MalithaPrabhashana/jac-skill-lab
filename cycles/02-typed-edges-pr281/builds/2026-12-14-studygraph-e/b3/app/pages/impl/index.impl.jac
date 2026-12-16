impl page -> JsxPage {
    has state: str = "loading";
    has error: str = "";

    async def check {
        me = await signed_in_as();
        if me == "" {
            state = "out";
            return;
        }
        try {
            cs: list[CourseInfo] = await list_courses();
            if len(cs) > 0 {
                last = str(localStorage.getItem("sg_last") or "");
                ids = [c.id for c in cs];
                navigate("/course/" + (last if last in ids else ids[0]) + "/notes");
                return;
            }
            state = "in";
        } except RemoteError as ex {
            error = ex.detail;
            state = "in";
        }
    }

    async can with entry {
        await check();
    }

    if state == "loading" {
        return <Spinner label="Loading StudyGraph…" big={True} center={True} />;
    }
    if state == "out" {
        return <AuthScreen onDone={check} />;
    }
    return <Shell current="">
        {<ErrorBox message={error} onRetry={check} /> if error != "" else None}
        <EmptyState
            icon="🎓"
            title="Create your first course"
            text="Each course keeps its own notes, concept map, quizzes and tutor chat. Start with the class you are studying for."
        >
            <div style={{"maxWidth": "420px", "margin": "0 auto"}}>
                <NewCourseForm autoFocus={True} />
            </div>
        </EmptyState>
    </Shell>;
}
