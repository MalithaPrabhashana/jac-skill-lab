"""The shapes the server sends the pages: courses, notes, concepts, quizzes, chat turns and progress."""

obj CourseView {
    has id: str,
        name: str,
        notes: int = 0,
        concepts: int = 0,
        mastery: float = 0.0,
        created: float = 0.0;
}

obj NoteView {
    has id: str,
        title: str,
        kind: str,
        status: str,
        error: str = "",
        created: float = 0.0,
        chars: int = 0,
        concepts: int = 0,
        preview: str = "",
        file_url: str = "";
}

obj NoteBody {
    has id: str,
        title: str,
        text: str,
        file_url: str = "",
        kind: str = "";
}

obj Progress {
    has stage: str,
        percent: int,
        message: str,
        done: bool = False,
        failed: bool = False,
        note: NoteView | None = None;
}

obj NoteRef {
    has id: str,
        title: str;
}

obj ConceptNode {
    has id: str,
        name: str,
        definition: str,
        difficulty: str,
        mastery: float = 0.0,
        reviews: int = 0,
        due: float = 0.0,
        last_score: float = 0.0,
        notes: list[NoteRef] = [];
}

obj LinkView {
    has id: str,
        source: str,
        target: str,
        kind: str,
        suggested: bool = False;
}

obj ConceptMap {
    has concepts: list[ConceptNode] = [],
        links: list[LinkView] = [];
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
    has id: str,
        position: int,
        kind: str,
        question: str,
        choices: list[str] = [],
        concept: str = "",
        answered: bool = False,
        response: str = "",
        score: float = 0.0,
        feedback: str = "",
        correct: str = "",
        answer_index: int = -1;
}

obj QuizView {
    has id: str,
        started: float,
        total: int,
        questions: list[QuestionView] = [];
}

obj QuizOverview {
    has concepts: int = 0,
        due: int = 0,
        fresh: int = 0,
        weak: int = 0,
        quizzes: int = 0,
        active: QuizView | None = None;
}

obj ResultRow {
    has concept: str,
        score: float,
        mastery: float,
        due: float;
}

obj ReviewItem {
    has id: str,
        name: str,
        mastery: float,
        reviews: int,
        due: float;
}

obj QuizResult {
    has id: str,
        score: float,
        total: int,
        answered: int,
        rows: list[ResultRow] = [],
        review_next: list[ReviewItem] = [];
}

obj ChatTurnView {
    has id: str,
        role: str,
        text: str,
        at: float = 0.0,
        citations: list[str] = [];
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        citations: list[str] = [],
        turn: ChatTurnView | None = None;
}

obj ConceptStat {
    has id: str,
        name: str,
        mastery: float,
        reviews: int,
        difficulty: str,
        due: float;
}

obj DayStat {
    has day: str,
        label: str,
        quizzes: int = 0,
        score: float = 0.0,
        active: bool = False;
}

obj CourseStat {
    has id: str,
        name: str,
        mastery: float,
        concepts: int,
        quizzes: int;
}

obj ProgressView {
    has mastery: float,
        concepts: list[ConceptStat],
        strong: int,
        learning: int,
        weak: int,
        unseen: int,
        streak: int,
        best_streak: int,
        active_days: int,
        quizzes: int,
        avg_score: float,
        week_quizzes: int,
        days: list[DayStat],
        courses: list[CourseStat];
}

obj DigestView {
    has written: float,
        overview: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}
