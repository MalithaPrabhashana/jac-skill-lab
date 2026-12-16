"""The values the server and the pages trade: courses, notes, concepts, quizzes, chat and progress."""

obj CourseInfo {
    has id: str,
        name: str,
        created: float = 0.0,
        notes: int = 0,
        concepts: int = 0,
        mastery: float = 0.0;
}

obj NoteInfo {
    has id: str,
        title: str,
        kind: str,
        status: str,
        error: str = "",
        created: float = 0.0,
        chars: int = 0,
        concepts: int = 0,
        file: File | None = None,
        preview: str = "",
        busy: bool = False;
}

obj Progress {
    has stage: str,
        message: str,
        pct: int = 0,
        done: bool = False,
        error: str = "",
        note: NoteInfo | None = None;
}

obj ConceptInfo {
    has id: str,
        name: str,
        definition: str,
        difficulty: str,
        mastery: float = 0.0,
        reviews: int = 0,
        next_review: float = 0.0,
        last_score: float = 0.0,
        sources: list[str] = [];
}

obj LinkInfo {
    has source: str,
        target: str,
        kind: str;
}

obj NoteRef {
    has id: str,
        title: str;
}

obj ConceptMap {
    has concepts: list[ConceptInfo] = [],
        links: list[LinkInfo] = [],
        notes: list[NoteRef] = [];
}

obj SuggestedLink {
    has source: str,
        target: str,
        source_name: str,
        target_name: str,
        kind: str,
        reason: str;
}

obj Suggestions {
    has links: list[SuggestedLink] = [],
        error: str = "";
}

obj QuestionView {
    has index: int,
        concept_id: str,
        concept: str,
        kind: str,
        prompt: str,
        choices: list[str] = [],
        answered: bool = False,
        answer: str = "",
        score: float = 0.0,
        feedback: str = "",
        correct: str = "";
}

obj QuizView {
    has id: str,
        created: float = 0.0,
        questions: list[QuestionView] = [],
        finished: bool = False,
        extra: int = 0;
}

obj QuizStart {
    has quiz: QuizView | None = None,
        error: str = "";
}

obj AnswerResult {
    has question: QuestionView | None = None,
        error: str = "";
}

obj ReviewItem {
    has concept_id: str,
        name: str,
        mastery: float = 0.0,
        reviews: int = 0,
        next_review: float = 0.0,
        score: float = 0.0;
}

obj QuizResults {
    has quiz_id: str,
        created: float = 0.0,
        score: float = 0.0,
        answered: int = 0,
        total: int = 0,
        items: list[ReviewItem] = [],
        review_next: list[ReviewItem] = [];
}

obj QuizOverview {
    has due: int = 0,
        total: int = 0,
        taken: int = 0,
        active: QuizView | None = None,
        last: QuizResults | None = None;
}

obj ChatEntry {
    has role: str,
        text: str,
        citations: list[str] = [],
        ts: float = 0.0,
        failed: bool = False;
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        citations: list[str] = [];
}

obj CourseMastery {
    has id: str,
        name: str,
        mastery: float = 0.0,
        concepts: int = 0,
        strong: int = 0,
        learning: int = 0,
        weak: int = 0,
        fresh: int = 0;
}

obj DayCount {
    has day: str,
        label: str,
        mine: int = 0,
        other: int = 0,
        score: float = 0.0;
}

obj WeeklySummary {
    has overview: str,
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [],
        created: float = 0.0,
        quizzes: int = 0,
        answers: int = 0;
}

obj SummaryResult {
    has summary: WeeklySummary | None = None,
        error: str = "",
        empty: bool = False;
}

obj ProgressView {
    has course: CourseMastery,
        courses: list[CourseMastery] = [],
        concepts: list[ConceptInfo] = [],
        streak: int = 0,
        best_streak: int = 0,
        studied_today: bool = False,
        days: list[DayCount] = [],
        quizzes_here: int = 0,
        quizzes_total: int = 0,
        answers_here: int = 0,
        average_here: float = 0.0,
        last_activity: float = 0.0,
        summary: WeeklySummary | None = None;
}
