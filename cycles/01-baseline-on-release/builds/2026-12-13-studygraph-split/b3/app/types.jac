obj CourseInfo {
    has id: str,
        name: str,
        created: str,
        note_count: int = 0,
        concept_count: int = 0,
        mastery: float = 0.0;
}

obj NoteInfo {
    has id: str,
        title: str,
        kind: str,
        ctype: str,
        status: str,
        error: str,
        created: str,
        chars: int,
        concept_count: int,
        file_url: str;
}

obj NoteDetail {
    has info: NoteInfo,
        text: str,
        concepts: list[str];
}

obj Progress {
    has stage: str,
        message: str,
        percent: int,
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
        definition: str,
        difficulty: str,
        mastery: float,
        reviews: int,
        due: str,
        note_count: int;
}

obj LinkInfo {
    has id: str,
        source: str,
        target: str,
        kind: str,
        suggested: bool;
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
        link_id: str;
}

obj ConceptDetail {
    has concept: ConceptInfo,
        linked: list[LinkedConcept],
        notes: list[NoteRef],
        last_score: float,
        interval_days: float;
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
        choices: list[str],
        answered: bool,
        answer: str,
        score: float,
        feedback: str,
        right_points: str,
        missing_points: str,
        correct_index: int,
        expected: str;
}

obj QuizView {
    has id: str,
        created: str,
        finished: bool,
        questions: list[QuestionView];
}

obj QuizSummary {
    has id: str,
        created: str,
        finished_at: str,
        score: float,
        count: int;
}

obj QuizHome {
    has active: QuizView | None,
        due_count: int,
        concept_count: int,
        next_due: str,
        recent: list[QuizSummary];
}

obj ConceptResult {
    has concept_id: str,
        name: str,
        score: float,
        mastery_before: float,
        mastery: float,
        next_due: str,
        interval_days: int;
}

obj QuizResult {
    has id: str,
        score: float,
        finished_at: str,
        items: list[ConceptResult],
        review_next: list[ConceptInfo];
}

obj ChatMsg {
    has role: str,
        text: str,
        sources: list[str] = [],
        created: str = "",
        failed: bool = False;
}

obj ChatPiece {
    has kind: str,
        text: str = "",
        sources: list[str] = [];
}

obj DayCount {
    has day: str,
        quizzes: int,
        studied: bool;
}

obj CourseMastery {
    has id: str,
        name: str,
        mastery: float,
        concept_count: int,
        strong: int,
        learning: int,
        weak: int;
}

obj WeeklySummary {
    has overview: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str],
        generated: str;
}

obj ProgressReport {
    has courses: list[CourseMastery],
        concepts: list[ConceptInfo],
        streak: int,
        best_streak: int,
        quizzes_total: int,
        quizzes_week: int,
        avg_score_week: float,
        days: list[DayCount];
}
