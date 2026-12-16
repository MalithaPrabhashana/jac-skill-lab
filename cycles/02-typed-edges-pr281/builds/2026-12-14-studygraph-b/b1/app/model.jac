"""The shapes the server sends the pages: courses, notes, processing steps, concepts, quizzes, chat and progress."""

obj CourseView {
    has id: str,
        name: str,
        notes: int = 0,
        concepts: int = 0,
        mastery: float = 0.0,
        due: int = 0;
}

obj NoteView {
    has id: str,
        title: str,
        kind: str,
        status: str,
        error: str = "",
        created: float = 0.0,
        concepts: int = 0,
        chars: int = 0,
        preview: str = "",
        file: File | None = None;
}

obj NoteDetail {
    has note: NoteView,
        text: str = "",
        concept_names: list[str] = [];
}

obj Step {
    has stage: str,
        label: str,
        percent: int = 0,
        done: bool = False,
        error: str = "";
}

obj ConceptView {
    has id: str,
        name: str,
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        reviews: int = 0,
        due: float = 0.0,
        sources: int = 0,
        links: int = 0;
}

obj LinkView {
    has source: str,
        target: str,
        kind: str,
        reason: str = "",
        source_name: str = "",
        target_name: str = "";
}

obj ConceptMap {
    has concepts: list[ConceptView] = [],
        links: list[LinkView] = [];
}

obj LinkedConcept {
    has id: str,
        name: str,
        kind: str,
        outgoing: bool = True,
        mastery: float = 0.0,
        reviews: int = 0;
}

obj SourceNote {
    has id: str,
        title: str,
        excerpt: str = "";
}

obj ConceptDetail {
    has concept: ConceptView,
        linked: list[LinkedConcept] = [],
        sources: list[SourceNote] = [],
        last_score: float = -1.0;
}

obj AnswerResult {
    has index: int,
        correct: bool = False,
        score: float = 0.0,
        your_answer: str = "",
        correct_answer: str = "",
        explanation: str = "",
        right: str = "",
        missing: str = "",
        feedback: str = "",
        mastery: float = 0.0,
        next_review: float = 0.0;
}

obj QuestionView {
    has index: int,
        concept_id: str,
        concept_name: str,
        kind: str,
        prompt: str,
        options: list[str] = [],
        result: AnswerResult | None = None;
}

obj QuizView {
    has id: str,
        created: float = 0.0,
        finished: bool = False,
        due_count: int = 0,
        questions: list[QuestionView] = [];
}

obj QuizResult {
    has id: str,
        score: float = 0.0,
        correct: int = 0,
        total: int = 0,
        questions: list[QuestionView] = [],
        review_next: list[ConceptView] = [];
}

obj QuizSummary {
    has id: str,
        created: float = 0.0,
        finished: float = 0.0,
        score: float = 0.0,
        total: int = 0;
}

obj QuizHome {
    has concepts: int = 0,
        due: int = 0,
        active: QuizView | None = None,
        recent: list[QuizSummary] = [];
}

obj ChatTurnView {
    has role: str,
        text: str,
        citations: list[str] = [],
        created: float = 0.0;
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        citations: list[str] = [];
}

obj TutorHome {
    has turns: list[ChatTurnView] = [],
        starters: list[str] = [],
        notes: int = 0;
}

obj DayStat {
    has day: str,
        quizzes: int = 0,
        answers: int = 0,
        score: float = 0.0;
}

obj SummaryView {
    has headline: str = "",
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [],
        generated: float = 0.0;
}

obj ProgressView {
    has mastery: float = 0.0,
        strong: int = 0,
        learning: int = 0,
        weak: int = 0,
        unseen: int = 0,
        due: int = 0,
        streak: int = 0,
        best_streak: int = 0,
        quizzes: int = 0,
        concepts: list[ConceptView] = [],
        days: list[DayStat] = [],
        summary: SummaryView | None = None;
}

obj OverviewView {
    has streak: int = 0,
        best_streak: int = 0,
        studied_today: bool = False,
        quizzes: int = 0,
        courses: list[CourseView] = [],
        days: list[DayStat] = [];
}
