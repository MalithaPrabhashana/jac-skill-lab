"""The shapes StudyGraph's server and pages share: views of courses, notes, concepts, quizzes, chat and progress."""

obj CourseView {
    has id: str,
        name: str,
        created: str,
        note_count: int = 0,
        concept_count: int = 0,
        mastery: float = 0.0,
        due_count: int = 0;
}

obj NoteView {
    has id: str,
        title: str,
        kind: str,
        status: str,
        error: str = "",
        created: str = "",
        chars: int = 0,
        concept_count: int = 0,
        preview: str = "",
        doc: File | None = None;
}

obj NoteText {
    has id: str,
        title: str,
        kind: str,
        text: str,
        doc: File | None = None;
}

obj Progress {
    has stage: str,
        percent: int,
        message: str,
        done: bool = False,
        failed: bool = False;
}

obj MapNode {
    has id: str,
        name: str,
        difficulty: str,
        mastery: float,
        reviews: int,
        degree: int = 0;
}

obj MapLink {
    has source: str,
        target: str,
        kind: str,
        suggested: bool = False;
}

obj MapData {
    has concepts: list[MapNode],
        links: list[MapLink];
}

obj SourceRef {
    has id: str,
        title: str;
}

obj LinkRef {
    has id: str,
        name: str,
        kind: str,
        outgoing: bool,
        mastery: float = 0.0;
}

obj ConceptDetail {
    has id: str,
        name: str,
        definition: str,
        difficulty: str,
        mastery: float,
        reviews: int,
        next_review: str,
        last_score: float,
        sources: list[SourceRef],
        links: list[LinkRef];
}

obj LinkSuggestion {
    has source_id: str,
        source: str,
        target_id: str,
        target: str,
        kind: str,
        reason: str;
}

obj QuizQuestion {
    has index: int,
        kind: str,
        concept: str,
        question: str,
        choices: list[str] = [];
}

obj AnswerResult {
    has index: int,
        concept: str,
        kind: str,
        question: str,
        response: str,
        score: float,
        feedback: str,
        right_answer: str,
        correct_points: list[str] = [],
        missing_points: list[str] = [],
        mastery_before: float = 0.0,
        mastery_after: float = 0.0;
}

obj QuizState {
    has id: str,
        created: str,
        practice: bool,
        questions: list[QuizQuestion],
        answers: list[AnswerResult],
        finished: bool;
}

obj ReviewItem {
    has concept_id: str,
        name: str,
        mastery: float,
        next_review: str,
        last_score: float = -1.0;
}

obj QuizSummary {
    has id: str,
        score: float,
        total: int,
        answers: list[AnswerResult],
        review_next: list[ReviewItem];
}

obj QuizHistoryItem {
    has id: str,
        created: str,
        score: float,
        total: int,
        finished: bool;
}

obj QuizOverview {
    has concept_count: int,
        due_count: int,
        active: str,
        history: list[QuizHistoryItem],
        due: list[ReviewItem];
}

obj ChatEntry {
    has id: str,
        role: str,
        text: str,
        at: str,
        citations: list[str] = [],
        grounded: bool = True;
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        citations: list[str] = [],
        grounded: bool = True;
}

obj ConceptStat {
    has id: str,
        name: str,
        mastery: float,
        reviews: int,
        next_review: str,
        difficulty: str;
}

obj DayStat {
    has day: str,
        quizzes: int,
        average: float,
        active: bool;
}

obj CourseStat {
    has id: str,
        name: str,
        mastery: float,
        concept_count: int;
}

obj SummaryView {
    has overview: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str],
        generated: str;
}

obj ProgressReport {
    has course: str,
        mastery: float,
        concept_count: int,
        weak_count: int,
        learning_count: int,
        strong_count: int,
        due_count: int,
        streak: int,
        best_streak: int,
        quizzes_total: int,
        quizzes_week: int,
        average_week: float,
        concepts: list[ConceptStat],
        days: list[DayStat],
        courses: list[CourseStat],
        summary: SummaryView | None = None;
}
