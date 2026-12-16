"""The records the server sends the pages: courses, notes, concepts, quizzes, chat turns and progress."""

obj CourseInfo {
    has id: str,
        name: str,
        notes: int,
        concepts: int,
        mastery: float,
        due: int;
}

obj NoteInfo {
    has id: str,
        title: str,
        kind: str,
        status: str,
        stage: str,
        error: str,
        made: str,
        chars: int,
        concepts: int,
        url: str;
}

obj NoteRef {
    has id: str,
        title: str;
}

obj NoteDetail {
    has id: str,
        title: str,
        kind: str,
        text: str,
        url: str,
        concepts: list[str];
}

obj Step {
    has kind: str,
        message: str,
        percent: int,
        added: int,
        merged: int,
        links: int;
}

obj ConceptNode {
    has id: str,
        name: str,
        definition: str,
        difficulty: str,
        mastery: float,
        reviews: int,
        due: str,
        sources: int;
}

obj ConceptLink {
    has id: str,
        source: str,
        target: str,
        kind: str;
}

obj ConceptMap {
    has concepts: list[ConceptNode],
        links: list[ConceptLink];
}

obj LinkedConcept {
    has id: str,
        link_id: str,
        name: str,
        kind: str,
        outgoing: bool,
        mastery: float;
}

obj ConceptDetail {
    has concept: ConceptNode,
        linked: list[LinkedConcept],
        notes: list[NoteRef];
}

obj LinkSuggestion {
    has source_id: str,
        source: str,
        target_id: str,
        target: str,
        kind: str,
        why: str;
}

obj Suggestions {
    has ok: bool,
        error: str,
        items: list[LinkSuggestion];
}

obj QuizQuestion {
    has id: str,
        n: int,
        kind: str,
        concept_id: str,
        concept: str,
        prompt: str,
        options: list[str],
        answered: bool,
        given: str,
        correct_index: int,
        ideal: str,
        score: float,
        feedback: str,
        explanation: str;
}

obj QuizView {
    has id: str,
        made: str,
        status: str,
        questions: list[QuizQuestion];
}

obj QuizStart {
    has ok: bool,
        error: str,
        quiz: QuizView | None;
}

obj AnswerResult {
    has ok: bool,
        error: str,
        question: QuizQuestion | None,
        mastery: float,
        due: str;
}

obj ReviewItem {
    has id: str,
        name: str,
        score: float,
        mastery: float,
        due: str;
}

obj QuizResult {
    has id: str,
        made: str,
        score: float,
        total: int,
        answered: int,
        items: list[ReviewItem],
        review_next: list[ReviewItem];
}

obj ChatTurn {
    has role: str,
        text: str,
        sources: list[NoteRef],
        made: str,
        failed: bool;
}

obj ChatPiece {
    has kind: str,
        text: str,
        sources: list[NoteRef];
}

obj DayStat {
    has day: str,
        quizzes: int,
        answers: int,
        score: float,
        active: bool;
}

obj WeeklySummary {
    has made: str,
        overview: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}

obj SummaryResult {
    has ok: bool,
        error: str,
        summary: WeeklySummary | None;
}

obj ProgressView {
    has course_mastery: float,
        concepts: list[ConceptNode],
        courses: list[CourseInfo],
        streak: int,
        best_streak: int,
        days: list[DayStat],
        quizzes_total: int,
        quizzes_week: int,
        fresh: int,
        weak: int,
        learning: int,
        strong: int,
        summary: WeeklySummary | None;
}
