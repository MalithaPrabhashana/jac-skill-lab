"""The shapes that cross between StudyGraph's server and its page: courses, notes, concepts, quizzes, chat, progress."""

obj CourseInfo {
    has id: str,
        name: str,
        created: float,
        notes: int = 0,
        concepts: int = 0,
        mastery: float = 0.0;
}

obj NoteInfo {
    has id: str,
        title: str,
        kind: str,
        status: str,
        stage: str = "",
        error: str = "",
        created: float = 0.0,
        chars: int = 0,
        concepts: int = 0,
        file_url: str = "",
        preview: str = "";
}

obj NoteText {
    has id: str,
        title: str,
        text: str,
        concepts: list[str] = [],
        file_url: str = "";
}

obj ProcessStep {
    has stage: str,
        message: str,
        percent: int,
        done: bool = False,
        failed: bool = False;
}

obj ConceptInfo {
    has id: str,
        name: str,
        definition: str,
        difficulty: str,
        mastery: float = 0.0,
        next_review: float = 0.0,
        reviews: int = 0,
        sources: list[str] = [];
}

obj LinkInfo {
    has id: str,
        source: str,
        target: str,
        kind: str,
        suggested: bool = False;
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

obj LinkedConcept {
    has id: str,
        name: str,
        kind: str,
        outgoing: bool,
        mastery: float = 0.0,
        link_id: str = "";
}

obj ConceptDetail {
    has concept: ConceptInfo,
        linked: list[LinkedConcept] = [],
        notes: list[NoteRef] = [];
}

obj LinkSuggestion {
    has source_id: str,
        target_id: str,
        source_name: str,
        target_name: str,
        kind: str,
        reason: str = "";
}

obj SuggestResult {
    has suggestions: list[LinkSuggestion] = [],
        error: str = "";
}

obj QuizQuestion {
    has index: int,
        kind: str,
        prompt: str,
        options: list[str] = [],
        concept_id: str = "",
        concept_name: str = "",
        answered: bool = False,
        response: str = "",
        score: float = 0.0;
}

obj GradeView {
    has index: int,
        score: float,
        correct: bool,
        feedback: str,
        right_points: list[str] = [],
        missing_points: list[str] = [],
        correct_answer: str = "",
        error: str = "";
}

obj QuizView {
    has id: str = "",
        questions: list[QuizQuestion] = [],
        grades: list[GradeView] = [],
        extra: bool = False,
        error: str = "";
}

obj ConceptResult {
    has concept_id: str,
        name: str,
        score: float,
        before: float,
        after: float,
        next_review: float;
}

obj QuizResult {
    has id: str,
        score: float,
        answered: int,
        total: int,
        results: list[ConceptResult] = [],
        review_next: list[ConceptInfo] = [];
}

obj QuizSummary {
    has id: str,
        created: float,
        score: float,
        total: int,
        finished: bool;
}

obj QuizOverview {
    has due: int,
        total: int,
        history: list[QuizSummary] = [],
        open: QuizView | None = None,
        review_next: list[ConceptInfo] = [];
}

obj Citation {
    has marker: str,
        note_id: str,
        title: str;
}

obj ChatTurn {
    has id: str,
        role: str,
        text: str,
        citations: list[Citation] = [],
        created: float = 0.0;
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        citations: list[Citation] = [],
        turn_id: str = "";
}

obj DayCount {
    has day: str,
        quizzes: int = 0,
        score: float = 0.0,
        active: bool = False;
}

obj CourseProgress {
    has id: str,
        name: str,
        mastery: float,
        concepts: int,
        strong: int,
        learning: int,
        weak: int;
}

obj WeeklySummary {
    has generated: float,
        overview: str,
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [];
}

obj ProgressView {
    has courses: list[CourseProgress] = [],
        concepts: list[ConceptInfo] = [],
        streak: int = 0,
        best_streak: int = 0,
        days: list[DayCount] = [],
        total_quizzes: int = 0,
        week_quizzes: int = 0,
        summary: WeeklySummary | None = None;
}

obj SummaryResult {
    has summary: WeeklySummary | None = None,
        error: str = "";
}
