"""The shapes the server sends the pages: courses, notes, processing progress and their summaries."""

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
        error: str = "",
        created: float = 0.0,
        chars: int = 0,
        concepts: int = 0,
        file_url: str = "";
}

obj NoteDetail {
    has info: NoteInfo,
        text: str,
        concept_names: list[str] = [];
}

obj Progress {
    has stage: str,
        message: str,
        percent: int,
        done: bool = False,
        failed: bool = False;
}

obj NoteRef {
    has id: str,
        title: str;
}

obj ConceptInfo {
    has id: str,
        name: str,
        definition: str,
        difficulty: str,
        mastery: float = 0.0,
        band: str = "weak",
        reviews: int = 0,
        next_review: float = 0.0,
        last_score: float = -1.0,
        sources: list[NoteRef] = [];
}

obj LinkInfo {
    has id: str,
        source: str,
        target: str,
        kind: str,
        reason: str = "";
}

obj ConceptGraph {
    has concepts: list[ConceptInfo] = [],
        links: list[LinkInfo] = [];
}

obj LinkSuggestion {
    has source: str,
        target: str,
        source_name: str,
        target_name: str,
        kind: str,
        reason: str;
}

obj QuestionView {
    has index: int,
        concept_id: str,
        concept_name: str,
        kind: str,
        prompt: str,
        options: list[str] = [],
        answered: bool = False,
        answer: str = "",
        chosen: int = -1,
        correct_index: int = -1,
        score: float = 0.0,
        feedback: str = "",
        missing: str = "",
        model_answer: str = "";
}

obj QuizView {
    has id: str,
        created: float,
        finished: bool = False,
        questions: list[QuestionView] = [];
}

obj QuizStatus {
    has total: int = 0,
        due: int = 0,
        next_due: float = 0.0,
        active: QuizView | None = None;
}

obj ReviewItem {
    has concept_id: str,
        name: str,
        mastery: float,
        band: str,
        next_review: float,
        last_score: float = -1.0;
}

obj QuizResult {
    has quiz: QuizView,
        score: float,
        correct: int,
        review_next: list[ReviewItem] = [],
        reviewed: list[ReviewItem] = [];
}

obj QuizSummary {
    has id: str,
        created: float,
        finished_at: float,
        score: float,
        count: int;
}

obj ChatMessage {
    has role: str,
        text: str,
        created: float = 0.0,
        citations: list[NoteRef] = [],
        failed: bool = False;
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        citations: list[NoteRef] = [];
}

obj CourseStanding {
    has id: str,
        name: str,
        concepts: int = 0,
        mastery: float = 0.0,
        strong: int = 0,
        learning: int = 0,
        weak: int = 0,
        unseen: int = 0;
}

obj DayCount {
    has day: str,
        quizzes: int = 0,
        questions: int = 0,
        score: float = 0.0;
}

obj WeeklySummary {
    has overview: str,
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [],
        created: float = 0.0,
        outdated: bool = False;
}

obj ProgressView {
    has course: CourseStanding,
        courses: list[CourseStanding] = [],
        concepts: list[ConceptInfo] = [],
        streak: int = 0,
        best_streak: int = 0,
        studied_today: bool = False,
        active_days: list[str] = [],
        days: list[DayCount] = [],
        quizzes_total: int = 0,
        quizzes_week: int = 0,
        average_score: float = 0.0,
        summary: WeeklySummary | None = None;
}
