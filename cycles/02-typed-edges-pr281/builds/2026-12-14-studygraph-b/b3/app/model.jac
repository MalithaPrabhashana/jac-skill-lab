"""The shapes the server and the pages share: courses, notes, concepts, quizzes, chat turns and progress."""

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
        file_url: str = "",
        running: bool = False;
}

obj NoteDetail {
    has info: NoteInfo,
        text: str,
        concepts: list[str] = [];
}

obj Progress {
    has stage: str,
        label: str,
        percent: int = 0,
        error: str = "",
        note: NoteInfo | None = None;
}

obj ConceptInfo {
    has id: str,
        name: str,
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        reviews: int = 0,
        due: float = 0.0,
        level: str = "weak",
        notes: int = 0;
}

obj LinkInfo {
    has source: str,
        target: str,
        kind: str,
        suggested: bool = False;
}

obj ConceptMap {
    has concepts: list[ConceptInfo] = [],
        links: list[LinkInfo] = [];
}

obj LinkedConcept {
    has id: str,
        name: str,
        kind: str,
        outgoing: bool,
        level: str = "weak";
}

obj NoteRef {
    has id: str,
        title: str;
}

obj ConceptDetail {
    has info: ConceptInfo,
        linked: list[LinkedConcept] = [],
        sources: list[NoteRef] = [];
}

obj LinkSuggestion {
    has source_id: str,
        source: str,
        target_id: str,
        target: str,
        kind: str,
        reason: str;
}

obj SuggestResult {
    has suggestions: list[LinkSuggestion] = [],
        error: str = "";
}

obj QuestionView {
    has index: int,
        concept: str,
        kind: str,
        prompt: str,
        choices: list[str] = [],
        answered: bool = False,
        answer: str = "",
        score: float = 0.0;
}

obj QuizStart {
    has quiz_id: str = "",
        questions: list[QuestionView] = [],
        practice: bool = False,
        error: str = "";
}

obj GradeView {
    has index: int,
        score: float = 0.0,
        correct: bool = False,
        right: str = "",
        missing: str = "",
        feedback: str = "",
        expected: str = "",
        mastery: float = 0.0,
        error: str = "";
}

obj ReviewItem {
    has id: str,
        name: str,
        mastery: float,
        level: str,
        due: float;
}

obj QuizResult {
    has quiz_id: str,
        score: float = 0.0,
        answered: int = 0,
        total: int = 0,
        grades: list[GradeView] = [],
        questions: list[QuestionView] = [],
        review_next: list[ReviewItem] = [];
}

obj ChatTurn {
    has role: str,
        text: str,
        sources: list[NoteRef] = [],
        at: float = 0.0,
        failed: bool = False;
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        sources: list[NoteRef] = [];
}

obj DayCount {
    has day: str,
        quizzes: int = 0,
        average: float = 0.0,
        active: bool = False;
}

obj SummaryInfo {
    has headline: str = "",
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [],
        made: float = 0.0;
}

obj SummaryResult {
    has summary: SummaryInfo | None = None,
        error: str = "";
}

obj ProgressInfo {
    has course: CourseInfo,
        concepts: list[ConceptInfo] = [],
        weak: int = 0,
        learning: int = 0,
        strong: int = 0,
        streak: int = 0,
        quizzes_total: int = 0,
        days: list[DayCount] = [],
        courses: list[CourseInfo] = [],
        summary: SummaryInfo | None = None;
}

obj RecentQuiz {
    has id: str,
        finished: float = 0.0,
        score: float = 0.0,
        answered: int = 0,
        total: int = 0;
}

obj QuizStatus {
    has due: int = 0,
        total: int = 0,
        next_due: float = 0.0,
        open: QuizStart | None = None,
        open_answered: int = 0,
        recent: list[RecentQuiz] = [];
}
