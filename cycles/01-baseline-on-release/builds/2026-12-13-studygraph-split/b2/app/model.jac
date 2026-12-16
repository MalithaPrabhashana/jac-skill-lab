obj NoteRef {
    has id: str = "",
        title: str = "";
}

obj CourseInfo {
    has id: str = "",
        name: str = "",
        created: str = "",
        note_count: int = 0,
        concept_count: int = 0,
        mastery: float = 0.0,
        due_count: int = 0;
}

obj NoteInfo {
    has id: str = "",
        course_id: str = "",
        title: str = "",
        kind: str = "text",
        status: str = "queued",
        progress: int = 0,
        stage: str = "",
        error: str = "",
        created: str = "",
        file_url: str = "",
        ctype: str = "",
        size: int = 0,
        concept_count: int = 0,
        excerpt: str = "";
}

obj NoteDetail {
    has info: NoteInfo = NoteInfo(),
        text: str = "",
        concepts: list[NoteRef] = [];
}

obj Progress {
    has note_id: str = "",
        status: str = "",
        progress: int = 0,
        message: str = "",
        done: bool = False,
        error: str = "";
}

obj ConceptInfo {
    has id: str = "",
        name: str = "",
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        due: str = "",
        reviews: int = 0,
        last_score: float = -1.0,
        sources: list[NoteRef] = [];
}

obj LinkInfo {
    has source: str = "",
        target: str = "",
        kind: str = "related_to";
}

obj GraphData {
    has concepts: list[ConceptInfo] = [],
        links: list[LinkInfo] = [];
}

obj LinkedConcept {
    has id: str = "",
        name: str = "",
        kind: str = "",
        outgoing: bool = True,
        mastery: float = 0.0;
}

obj ConceptDetail {
    has concept: ConceptInfo = ConceptInfo(),
        linked: list[LinkedConcept] = [],
        excerpt: str = "";
}

obj LinkSuggestion {
    has source_id: str = "",
        source_name: str = "",
        target_id: str = "",
        target_name: str = "",
        kind: str = "related_to",
        reason: str = "";
}

obj QuestionResult {
    has score: float = 0.0,
        correct: bool = False,
        feedback: str = "",
        right_points: list[str] = [],
        missing_points: list[str] = [],
        correct_answer: str = "",
        your_answer: str = "";
}

obj QuizQuestion {
    has index: int = 0,
        concept_id: str = "",
        concept_name: str = "",
        kind: str = "mcq",
        prompt: str = "",
        choices: list[str] = [],
        answered: bool = False,
        result: QuestionResult = QuestionResult();
}

obj QuizInfo {
    has id: str = "",
        created: str = "",
        status: str = "active",
        questions: list[QuizQuestion] = [],
        score: float = 0.0,
        finished: str = "";
}

obj QuizSummary {
    has id: str = "",
        created: str = "",
        status: str = "",
        score: float = 0.0,
        count: int = 0;
}

obj QuizResults {
    has quiz: QuizInfo = QuizInfo(),
        review_next: list[ConceptInfo] = [];
}

obj ChatEntry {
    has id: str = "",
        role: str = "user",
        text: str = "",
        citations: list[NoteRef] = [],
        created: str = "",
        failed: bool = False;
}

obj ChatPiece {
    has kind: str = "text",
        text: str = "",
        citations: list[NoteRef] = [];
}

obj DayStat {
    has day: str = "",
        quizzes: int = 0,
        answers: int = 0,
        active: bool = False;
}

obj WeeklySummaryInfo {
    has generated: str = "",
        overview: str = "",
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [];
}

obj ProgressData {
    has courses: list[CourseInfo] = [],
        concepts: list[ConceptInfo] = [],
        streak: int = 0,
        best_streak: int = 0,
        days: list[DayStat] = [],
        total_quizzes: int = 0,
        avg_score: float = 0.0,
        summary: WeeklySummaryInfo = WeeklySummaryInfo();
}
