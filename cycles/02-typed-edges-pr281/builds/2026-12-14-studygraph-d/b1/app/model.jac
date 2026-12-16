"""The records the server and the pages both use: courses, notes, concepts, quizzes, chat and progress.

Every record here crosses between the server space and the browser space as JSON. Times are
seconds since the epoch, as floats."""

obj CourseInfo {
    has id: str,
        name: str,
        description: str = "",
        created: float = 0.0,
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
        percent: int = 0,
        error: str = "",
        created: float = 0.0,
        size: int = 0,
        chars: int = 0,
        concept_count: int = 0,
        source: File | None = None;
}

obj NoteDetail {
    has note: NoteInfo,
        text: str,
        concepts: list[str] = [];
}

obj Progress {
    has stage: str,
        percent: int,
        status: str,
        message: str = "";
}

obj ConceptInfo {
    has id: str,
        name: str,
        definition: str,
        difficulty: str,
        mastery: float,
        level: str,
        next_review: float = 0.0,
        reviews: int = 0,
        note_count: int = 0,
        due: bool = False;
}

obj LinkInfo {
    has id: str,
        source: str,
        target: str,
        kind: str;
}

obj ConceptMap {
    has concepts: list[ConceptInfo],
        links: list[LinkInfo];
}

obj LinkedConcept {
    has id: str,
        name: str,
        kind: str,
        outgoing: bool,
        level: str;
}

obj SourceNote {
    has id: str,
        title: str,
        kind: str;
}

obj ConceptDetail {
    has concept: ConceptInfo,
        linked: list[LinkedConcept],
        sources: list[SourceNote],
        last_score: float = -1.0,
        last_reviewed: float = 0.0;
}

obj LinkSuggestion {
    has source_id: str,
        source: str,
        target_id: str,
        target: str,
        kind: str,
        reason: str;
}

obj SuggestReply {
    has suggestions: list[LinkSuggestion] = [],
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
        verdict: str = "",
        right: str = "",
        missing: str = "",
        correct_answer: str = "";
}

obj MasteryChange {
    has concept_id: str,
        concept: str,
        before: float,
        after: float,
        level: str,
        next_review: float;
}

obj QuizView {
    has id: str,
        status: str,
        created: float,
        questions: list[QuestionView],
        current: int = 0,
        score: float = 0.0,
        changes: list[MasteryChange] = [],
        review_next: list[ConceptInfo] = [];
}

obj QuizReply {
    has quiz: QuizView | None = None,
        error: str = "";
}

obj QuizSummary {
    has id: str,
        created: float,
        status: str,
        score: float,
        questions: int;
}

obj ChatEntryView {
    has id: str,
        role: str,
        text: str,
        citations: list[str] = [],
        created: float = 0.0,
        failed: bool = False;
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        citations: list[str] = [];
}

obj DayStat {
    has day: str,
        quizzes: int = 0,
        questions: int = 0,
        average: float = 0.0,
        active: bool = False;
}

obj CourseProgress {
    has course: CourseInfo,
        concepts: list[ConceptInfo],
        weak: int,
        learning: int,
        strong: int,
        quizzes: list[QuizSummary],
        days: list[DayStat] = [];
}

obj Overview {
    has streak: int,
        best_streak: int,
        studied_today: bool,
        total_quizzes: int,
        days: list[DayStat],
        courses: list[CourseInfo];
}

obj WeeklySummary {
    has headline: str = "",
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [],
        generated: float = 0.0,
        error: str = "";
}
