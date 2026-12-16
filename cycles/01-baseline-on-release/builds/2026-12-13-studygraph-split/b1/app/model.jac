obj CourseInfo {
    has id: str,
        name: str,
        created: str = "",
        note_count: int = 0,
        concept_count: int = 0,
        mastery: float = 0.0,
        due_count: int = 0;
}

obj NoteInfo {
    has id: str,
        title: str,
        kind: str,
        status: str,
        stage: str = "",
        error: str = "",
        active: bool = False,
        concept_count: int = 0,
        size: int = 0,
        created: str = "",
        file_url: str = "",
        excerpt: str = "";
}

obj NoteText {
    has id: str,
        title: str,
        kind: str,
        text: str,
        file_url: str = "",
        concepts: list[str] = [];
}

obj Progress {
    has stage: str,
        message: str,
        percent: int = 0,
        error: str = "",
        note: NoteInfo | None = None;
}

obj SourceRef {
    has id: str,
        title: str;
}

obj ConceptInfo {
    has id: str,
        name: str,
        definition: str,
        difficulty: str,
        mastery: float = 0.0,
        reviews: int = 0,
        due: str = "",
        due_now: bool = True,
        last_score: float = -1.0,
        sources: list[SourceRef] = [];
}

obj LinkInfo {
    has id: str,
        source: str,
        target: str,
        relation: str,
        origin: str = "ai";
}

obj ConceptMap {
    has concepts: list[ConceptInfo],
        links: list[LinkInfo];
}

obj LinkSuggestion {
    has source_id: str,
        target_id: str,
        source_name: str,
        target_name: str,
        relation: str,
        reason: str;
}

obj SuggestResult {
    has suggestions: list[LinkSuggestion] = [],
        error: str = "";
}

obj QuestionView {
    has id: str,
        concept_id: str,
        concept_name: str,
        kind: str,
        prompt: str,
        choices: list[str] = [];
}

obj GradeResult {
    has question_id: str,
        score: float = 0.0,
        correct: bool = False,
        answer: str = "",
        choice: int = -1,
        feedback: str = "",
        right: list[str] = [],
        missing: list[str] = [],
        correct_answer: str = "",
        correct_index: int = -1,
        error: str = "";
}

obj QuizState {
    has id: str,
        created: str,
        practice: bool = False,
        questions: list[QuestionView] = [],
        grades: list[GradeResult] = [];
}

obj QuizStart {
    has quiz: QuizState | None = None,
        error: str = "";
}

obj ResultItem {
    has concept_id: str,
        concept_name: str,
        score: float,
        mastery: float,
        next_review: str;
}

obj QuizResult {
    has id: str,
        created: str = "",
        score: float = 0.0,
        items: list[ResultItem] = [],
        review_next: list[ConceptInfo] = [];
}

obj QuizSummary {
    has id: str,
        created: str,
        finished: str,
        score: float,
        count: int;
}

obj QuizHome {
    has due_count: int = 0,
        concept_count: int = 0,
        next_due: str = "",
        current: QuizState | None = None,
        history: list[QuizSummary] = [];
}

obj Citation {
    has number: int,
        id: str,
        title: str;
}

obj ChatTurn {
    has role: str,
        text: str,
        citations: list[Citation] = [],
        created: str = "";
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        citations: list[Citation] = [];
}

obj DayStat {
    has day: str,
        quizzes: int = 0,
        answers: int = 0,
        avg_score: float = -1.0,
        active: bool = False;
}

obj StreakInfo {
    has current: int = 0,
        best: int = 0,
        active_today: bool = False;
}

obj CourseProgress {
    has course: CourseInfo,
        concepts: list[ConceptInfo] = [],
        new_count: int = 0,
        weak_count: int = 0,
        learning_count: int = 0,
        strong_count: int = 0,
        streak: StreakInfo,
        days: list[DayStat] = [],
        total_quizzes: int = 0,
        all_courses: list[CourseInfo] = [];
}

obj WeeklySummary {
    has summary: str = "",
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [],
        generated: str = "",
        error: str = "";
}
