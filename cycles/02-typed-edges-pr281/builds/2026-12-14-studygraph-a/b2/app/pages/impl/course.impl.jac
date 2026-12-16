impl page(id: str, tab: str) -> JsxPage {
    has ready: bool = False;

    async can with entry {
        if await signed_in() {
            ready = True;
        } else {
            navigate("/");
        }
    }

    if not ready {
        return <div className="center fill"><Spinner label="Loading" /></div>;
    }
    body: any = <NotesTab courseId={id} />;
    if tab == "map" {
        body = <ConceptMapTab courseId={id} />;
    } elif tab == "quiz" {
        body = <QuizTab courseId={id} />;
    } elif tab == "tutor" {
        body = <TutorTab courseId={id} />;
    } elif tab == "progress" {
        body = <ProgressTab courseId={id} />;
    } elif tab != "notes" {
        body = <EmptyState
            icon="🚧"
            title="Coming soon"
            text="This part of StudyGraph is being built."
        />;
    }
    return <Shell activeId={id} activeTab={tab}>{body}</Shell>;
}
