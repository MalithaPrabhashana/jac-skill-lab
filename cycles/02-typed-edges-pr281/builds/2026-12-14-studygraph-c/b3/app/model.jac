"""The shapes the server and the pages exchange: courses, notes, concepts, quizzes, chat and progress."""

obj CourseInfo {
    has id: str,
        name: str,
        created: float,
        notes: int = 0,
        concepts: int = 0,
        mastery: float = 0.0,
        due: int = 0;
}

obj NoteInfo {
    has id: str,
        course_id: str,
        title: str,
        kind: str,
        status: str,
        stage: str = "",
        error: str = "",
        created: float = 0.0,
        concepts: int = 0,
        chars: int = 0,
        file_url: str = "";
}

obj NoteDetail {
    has info: NoteInfo,
        text: str,
        concepts: list[NoteRef] = [];
}

obj NoteRef {
    has id: str,
        title: str,
        label: str = "";
}

obj Progress {
    has stage: str,
        pct: int,
        message: str,
        note: NoteInfo | None = None,
        error: str = "";
}

obj ConceptInfo {
    has id: str,
        name: str,
        definition: str,
        difficulty: str,
        mastery: float = 0.0,
        reviews: int = 0,
        next_review: float = 0.0,
        notes: list[str] = [];
}

obj LinkInfo {
    has source: str,
        target: str,
        kind: str;
}

obj GraphView {
    has concepts: list[ConceptInfo] = [],
        links: list[LinkInfo] = [];
}

obj LinkedConcept {
    has id: str,
        name: str,
        kind: str,
        outgoing: bool,
        mastery: float = 0.0;
}

obj ConceptDetail {
    has concept: ConceptInfo,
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

obj QuestionView {
    has index: int,
        concept_id: str,
        concept: str,
        kind: str,
        prompt: str,
        options: list[str] = [],
        answered: bool = False,
        given: str = "",
        score: float = 0.0,
        correct: bool = False,
        feedback: str = "",
        correct_answer: str = "";
}

obj QuizView {
    has id: str,
        course_id: str,
        created: float,
        finished: bool = False,
        questions: list[QuestionView] = [];
}

obj ResultItem {
    has concept_id: str,
        concept: str,
        score: float,
        mastery_before: float,
        mastery_after: float,
        next_review: float;
}

obj QuizResult {
    has quiz_id: str,
        score: float,
        answered: int,
        total: int,
        items: list[ResultItem] = [],
        review_next: list[ConceptInfo] = [];
}

obj ChatEntry {
    has role: str,
        text: str,
        at: float = 0.0,
        citations: list[NoteRef] = [],
        sources: list[NoteRef] = [],
        failed: bool = False;
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        ref: NoteRef | None = None;
}

obj DayCount {
    has day: str,
        quizzes: int = 0,
        answers: int = 0,
        active: bool = False;
}

obj CourseMastery {
    has id: str,
        name: str,
        mastery: float,
        concepts: int,
        strong: int = 0,
        learning: int = 0,
        weak: int = 0;
}

obj WeeklySummaryView {
    has generated: float,
        headline: str,
        strong_areas: list[str] = [],
        weak_areas: list[str] = [],
        next_steps: list[str] = [];
}

obj Dashboard {
    has courses: list[CourseMastery] = [],
        concepts: list[ConceptInfo] = [],
        streak: int = 0,
        best_streak: int = 0,
        quizzes_total: int = 0,
        quizzes_week: int = 0,
        days: list[DayCount] = [],
        summary: WeeklySummaryView | None = None;
}
