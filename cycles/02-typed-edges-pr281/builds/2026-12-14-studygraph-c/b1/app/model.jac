"""The values the server and the pages exchange: courses, notes, concepts, quizzes, chat and progress."""

obj Outcome {
    has ok: bool = True,
        error: str = "";
}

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
        course_id: str,
        title: str,
        kind: str = "text",
        status: str = "uploaded",
        error: str = "",
        created: float = 0.0,
        size: int = 0,
        chars: int = 0,
        concept_count: int = 0,
        excerpt: str = "",
        file: File | None = None;
}

obj NoteDetail {
    has note: NoteInfo,
        text: str = "",
        concepts: list[str] = [];
}

obj Progress {
    has stage: str,
        percent: int = 0,
        message: str = "",
        done: bool = False,
        error: str = "";
}

obj NoteRef {
    has id: str,
        title: str;
}

obj ConceptInfo {
    has id: str,
        name: str,
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        reviews: int = 0,
        last_score: float = -1.0,
        next_review: float = 0.0,
        due: bool = True,
        notes: list[NoteRef] = [];
}

obj LinkInfo {
    has source: str,
        target: str,
        kind: str,
        reason: str = "",
        suggested: bool = False;
}

obj GraphView {
    has concepts: list[ConceptInfo] = [],
        links: list[LinkInfo] = [];
}

obj LinkSuggestions {
    has links: list[LinkInfo] = [],
        error: str = "";
}

obj QuizQuestion {
    has id: str,
        concept_id: str,
        concept_name: str,
        kind: str,
        prompt: str,
        options: list[str] = [],
        answered: bool = False,
        choice: int = -1,
        response: str = "",
        score: float = 0.0,
        feedback: str = "",
        correct_points: list[str] = [],
        missing_points: list[str] = [],
        correct_answer: str = "",
        error: str = "";
}

obj QuizView {
    has id: str,
        status: str = "active",
        practice: bool = False,
        created: float = 0.0,
        finished: float = 0.0,
        score: float = 0.0,
        questions: list[QuizQuestion] = [];
}

obj QuizBrief {
    has id: str,
        created: float,
        finished: float = 0.0,
        score: float = 0.0,
        count: int = 0,
        practice: bool = False;
}

obj QuizHome {
    has due_count: int = 0,
        concept_count: int = 0,
        active: QuizView | None = None,
        recent: list[QuizBrief] = [];
}

obj QuizStart {
    has quiz: QuizView | None = None,
        error: str = "";
}

obj ConceptResult {
    has concept_id: str,
        name: str,
        score: float,
        mastery: float,
        reviews: int,
        next_review: float;
}

obj QuizSummary {
    has quiz: QuizView,
        results: list[ConceptResult] = [],
        review_next: list[ConceptInfo] = [];
}

obj ChatTurn {
    has id: str,
        role: str,
        text: str,
        created: float = 0.0,
        citations: list[NoteRef] = [],
        grounded: bool = True,
        error: str = "";
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        turn: ChatTurn | None = None;
}

obj TutorState {
    has turns: list[ChatTurn] = [],
        suggestions: list[str] = [],
        note_count: int = 0;
}

obj MasteryBands {
    has strong: int = 0,
        learning: int = 0,
        weak: int = 0,
        fresh: int = 0;
}

obj CourseMastery {
    has course: CourseInfo,
        bands: MasteryBands;
}

obj DayActivity {
    has day: str,
        label: str,
        quizzes: int = 0,
        questions: int = 0,
        score: float = -1.0,
        chats: int = 0;
}

obj WeeklySummary {
    has created: float = 0.0,
        overview: str = "",
        strong_areas: list[str] = [],
        weak_areas: list[str] = [],
        next_steps: list[str] = [],
        error: str = "";
}

obj ProgressView {
    has course: CourseInfo,
        concepts: list[ConceptInfo] = [],
        bands: MasteryBands,
        courses: list[CourseMastery] = [],
        days: list[DayActivity] = [],
        streak: int = 0,
        best_streak: int = 0,
        active_today: bool = False,
        quizzes_total: int = 0,
        questions_total: int = 0,
        week_quizzes: int = 0,
        week_questions: int = 0,
        week_score: float = -1.0,
        summary: WeeklySummary | None = None,
        summary_stale: bool = True;
}
