"""The records the server sends the pages: courses, notes, concepts, quizzes, chat turns and progress."""

obj CourseView {
    has id: str,
        name: str,
        note_count: int = 0,
        concept_count: int = 0,
        mastery: float = 0.0,
        due_count: int = 0;
}

obj NoteView {
    has id: str,
        title: str,
        source: str,
        status: str,
        error: str = "",
        created: str = "",
        concept_count: int = 0,
        chars: int = 0,
        file_url: str = "";
}

obj NoteBody {
    has id: str,
        title: str,
        text: str;
}

obj Step {
    has stage: str,
        message: str,
        percent: int,
        done: bool = False,
        failed: bool = False;
}

obj ConceptView {
    has id: str,
        name: str,
        definition: str,
        difficulty: str,
        mastery: float = 0.0,
        reviews: int = 0,
        due: str = "",
        note_count: int = 0;
}

obj LinkView {
    has id: str,
        source: str,
        target: str,
        kind: str;
}

obj MapData {
    has concepts: list[ConceptView] = [],
        links: list[LinkView] = [];
}

obj NoteRef {
    has id: str,
        title: str,
        excerpt: str = "";
}

obj LinkedConcept {
    has id: str,
        name: str,
        kind: str,
        outgoing: bool;
}

obj ConceptDetail {
    has concept: ConceptView,
        linked: list[LinkedConcept] = [],
        sources: list[NoteRef] = [];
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
    has id: str,
        idx: int,
        kind: str,
        prompt: str,
        options: list[str] = [],
        concept: str = "",
        concept_id: str = "",
        answered: bool = False,
        response: str = "",
        score: float = 0.0,
        feedback: str = "",
        got_right: list[str] = [],
        missing: list[str] = [],
        answer_index: int = -1,
        model_answer: str = "",
        explanation: str = "";
}

obj QuizView {
    has id: str,
        created: str,
        status: str,
        questions: list[QuestionView] = [],
        note: str = "";
}

obj QuizSummary {
    has id: str,
        created: str,
        score: float,
        answered: int,
        total: int;
}

obj QuizHome {
    has due_count: int,
        concept_count: int,
        active: QuizView | None = None,
        recent: list[QuizSummary] = [];
}

obj ResultItem {
    has concept_id: str,
        concept: str,
        score: float,
        answered: bool,
        mastery: float,
        reviews: int,
        due: str;
}

obj QuizResult {
    has id: str,
        created: str,
        score: float,
        answered: int,
        total: int,
        items: list[ResultItem] = [],
        review_next: list[ConceptView] = [];
}

obj ChatTurnView {
    has role: str,
        text: str,
        cites: list[NoteRef] = [],
        covered: bool = True,
        at: str = "";
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        cites: list[NoteRef] = [],
        covered: bool = True;
}

obj DayStat {
    has day: str,
        answered: int = 0,
        quizzes: int = 0,
        score: float = -1.0,
        active: bool = False;
}

obj ScorePoint {
    has id: str,
        day: str,
        score: float,
        answered: int;
}

obj CourseProgress {
    has id: str,
        name: str,
        mastery: float,
        concept_count: int,
        strong: int = 0,
        learning: int = 0,
        weak: int = 0,
        fresh: int = 0,
        due_count: int = 0;
}

obj WeeklySummary {
    has week_of: str,
        generated: str,
        overview: str,
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [];
}

obj ProgressView {
    has course: CourseProgress,
        concepts: list[ConceptView] = [],
        days: list[DayStat] = [],
        scores: list[ScorePoint] = [],
        streak: int = 0,
        best_streak: int = 0,
        studied_today: bool = False,
        quizzes_total: int = 0,
        answered_total: int = 0,
        avg_score: float = -1.0,
        courses: list[CourseProgress] = [],
        summary: WeeklySummary | None = None,
        week_of: str = "";
}
