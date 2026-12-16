"""The shapes that cross between the server and the pages: courses, notes, concepts, quizzes, chat and progress."""

obj CourseView {
    has id: str,
        name: str,
        note_count: int = 0,
        concept_count: int = 0,
        due_count: int = 0,
        mastery: float = 0.0;
}

obj NoteView {
    has id: str,
        title: str,
        kind: str,
        status: str,
        error: str = "",
        stage: str = "",
        percent: int = 0,
        created: float = 0.0,
        chars: int = 0,
        concept_count: int = 0,
        preview: str = "",
        file_url: str = "";
}

obj ProgressStep {
    has stage: str,
        message: str = "",
        percent: int = 0,
        done: bool = False,
        failed: bool = False,
        note: NoteView | None = None;
}

obj ConceptView {
    has id: str,
        name: str,
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        reviews: int = 0,
        due: float = 0.0,
        last_review: float = 0.0,
        level: str = "new",
        note_count: int = 0;
}

obj LinkView {
    has source: str,
        target: str,
        kind: str,
        suggested: bool = False;
}

obj MapView {
    has concepts: list[ConceptView] = [],
        links: list[LinkView] = [];
}

obj NoteRef {
    has id: str,
        title: str;
}

obj LinkedConcept {
    has id: str,
        name: str,
        kind: str,
        outgoing: bool = True;
}

obj ConceptDetail {
    has concept: ConceptView,
        linked: list[LinkedConcept] = [],
        notes: list[NoteRef] = [];
}

obj LinkSuggestion {
    has source_id: str,
        source: str,
        target_id: str,
        target: str,
        kind: str,
        reason: str = "";
}

obj QuestionView {
    has position: int,
        concept_id: str = "",
        concept: str = "",
        difficulty: str = "medium",
        kind: str = "multiple_choice",
        prompt: str = "",
        options: list[str] = [],
        answered: bool = False,
        user_answer: str = "",
        score: float = 0.0,
        feedback: str = "",
        correct_option: int = -1,
        model_answer: str = "",
        explanation: str = "",
        mastery_before: float = 0.0,
        mastery_after: float = 0.0;
}

obj QuizView {
    has id: str,
        status: str = "active",
        created: float = 0.0,
        finished: float = 0.0,
        practice: bool = False,
        score: float = 0.0,
        answered: int = 0,
        questions: list[QuestionView] = [];
}

obj QuizSummary {
    has id: str,
        finished: float = 0.0,
        score: float = 0.0,
        questions: int = 0;
}

obj QuizOverview {
    has concept_count: int = 0,
        due_count: int = 0,
        recent: list[QuizSummary] = [];
}

obj MasteryChange {
    has concept_id: str,
        name: str,
        before: float = 0.0,
        after: float = 0.0,
        score: float = 0.0;
}

obj ReviewItem {
    has id: str,
        name: str,
        mastery: float = 0.0,
        due: float = 0.0,
        reviews: int = 0;
}

obj QuizResult {
    has quiz: QuizView,
        correct: int = 0,
        total: int = 0,
        changes: list[MasteryChange] = [],
        review_next: list[ReviewItem] = [];
}

obj ChatView {
    has id: str,
        role: str,
        text: str = "",
        cites: list[NoteRef] = [],
        failed: bool = False,
        at: float = 0.0;
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        message: ChatView | None = None;
}

obj CourseProgress {
    has course_id: str,
        name: str,
        mastery: float = 0.0,
        concepts: int = 0,
        strong: int = 0,
        learning: int = 0,
        weak: int = 0,
        unseen: int = 0,
        quizzes: int = 0;
}

obj ConceptStatView {
    has id: str,
        name: str,
        mastery: float = 0.0,
        reviews: int = 0,
        level: str = "new",
        due: float = 0.0;
}

obj DayCount {
    has day: str,
        label: str = "",
        quizzes: int = 0,
        average: float = 0.0,
        active: bool = False;
}

obj ProgressView {
    has courses: list[CourseProgress] = [],
        concepts: list[ConceptStatView] = [],
        streak: int = 0,
        best_streak: int = 0,
        days: list[DayCount] = [],
        total_quizzes: int = 0,
        week_quizzes: int = 0;
}

obj SummaryView {
    has overview: str = "",
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [],
        generated: float = 0.0;
}
