"""The shapes that cross between the server and the pages: courses, notes, concepts, quizzes, chat and progress."""

obj CourseView {
    has id: str,
        name: str,
        created: str,
        notes: int = 0,
        concepts: int = 0,
        mastery: float = 0.0;
}

obj NoteView {
    has id: str,
        title: str,
        kind: str,
        created: str,
        status: str = "queued",
        stage: str = "",
        progress: int = 0,
        error: str = "",
        chars: int = 0,
        concepts: int = 0;
}

obj NoteText {
    has id: str,
        title: str,
        kind: str,
        text: str,
        image_url: str = "";
}

obj Progress {
    has note: NoteView,
        message: str,
        done: bool = False,
        failed: bool = False;
}

obj NoteRef {
    has id: str,
        title: str;
}

obj ConceptNode {
    has id: str,
        name: str,
        definition: str,
        difficulty: str,
        mastery: float = 0.0,
        reviews: int = 0,
        due: str = "",
        notes: list[NoteRef] = [];
}

obj ConceptLink {
    has source: str,
        target: str,
        kind: str,
        reason: str = "";
}

obj ConceptGraph {
    has nodes: list[ConceptNode],
        links: list[ConceptLink];
}

obj LinkSuggestion {
    has source: str,
        source_name: str,
        target: str,
        target_name: str,
        kind: str,
        reason: str;
}

obj QuizQuestion {
    has index: int,
        concept_id: str,
        concept_name: str,
        kind: str,
        question: str,
        choices: list[str] = [];
}

obj AnswerResult {
    has index: int,
        given: str,
        score: float,
        correct: bool,
        explanation: str,
        right_points: list[str] = [],
        missing_points: list[str] = [],
        correct_answer: str = "",
        correct_index: int = -1,
        mastery: float = 0.0,
        next_due: str = "";
}

obj QuizStart {
    has id: str,
        started: str,
        questions: list[QuizQuestion],
        answers: list[AnswerResult] = [],
        due_count: int = 0,
        practice_count: int = 0;
}

obj ResultRow {
    has concept_id: str,
        concept_name: str,
        score: float,
        mastery: float,
        next_due: str;
}

obj ReviewItem {
    has concept_id: str,
        concept_name: str,
        mastery: float,
        due: str,
        reason: str;
}

obj QuizSummary {
    has id: str,
        started: str,
        finished: str,
        score: float,
        answered: int,
        total: int,
        results: list[ResultRow] = [],
        review_next: list[ReviewItem] = [];
}

obj QuizHistoryRow {
    has id: str,
        finished: str,
        score: float,
        answered: int;
}

obj QuizOverview {
    has total: int,
        due_now: int,
        unreviewed: int,
        next_due: str,
        history: list[QuizHistoryRow] = [],
        open_quiz: QuizStart | None = None;
}

obj Citation {
    has n: int,
        note_id: str,
        note_title: str;
}

obj ChatTurn {
    has role: str,
        text: str,
        at: str,
        citations: list[Citation] = [],
        covered: bool = True;
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        citations: list[Citation] = [],
        covered: bool = True;
}

obj ConceptMastery {
    has id: str,
        name: str,
        mastery: float,
        reviews: int,
        due: str,
        difficulty: str;
}

obj DayCount {
    has day: str,
        quizzes: int,
        score: float = 0.0,
        active: bool = False;
}

obj WeeklyView {
    has generated: str,
        headline: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}

obj ProgressView {
    has course: CourseView,
        concepts: list[ConceptMastery],
        days: list[DayCount],
        courses: list[CourseView],
        streak: int,
        best_streak: int,
        active_today: bool,
        quizzes_total: int,
        quizzes_week: int,
        week_score: float,
        due_now: int,
        weekly: WeeklyView | None = None;
}
