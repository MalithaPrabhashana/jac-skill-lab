enum Stage {
    WAITING,
    READING,
    EXTRACTING,
    LINKING,
    READY,
    FAILED,
}

obj CourseCard {
    has id: str,
        name: str,
        notes: int = 0,
        concepts: int = 0,
        due: int = 0,
        mastery: float = 0.0;
}

obj NoteCard {
    has id: str,
        title: str,
        file: File,
        stage: Stage,
        progress: float,
        added: float,
        concepts: int = 0,
        error: str = "";
}

obj NotePage {
    has title: str,
        text: str,
        file: File;
}

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

enum Relation {
    PREREQUISITE_OF,
    PART_OF,
    RELATED_TO,
}

obj Source {
    has note_id: str,
        title: str,
        quote: str;
}

obj ConceptCard {
    has id: str,
        name: str,
        definition: str,
        difficulty: Difficulty,
        mastery: float,
        reviews: int,
        reviewed: float,
        due: float,
        sources: list[Source];
}

obj LinkCard {
    has source: str,
        target: str,
        kind: Relation,
        why: str;
}

obj ConceptMap {
    has concepts: list[ConceptCard],
        links: list[LinkCard];
}

sem Relation.PREREQUISITE_OF = "The source must be understood before the target.";
sem Relation.PART_OF = "The source is a component, stage or kind of the target.";
sem Relation.RELATED_TO = "They are compared, contrasted or work together, and neither of the "
    "others fits.";

obj QuestionView {
    has id: str,
        concept: str,
        prompt: str,
        choices: list[str],
        given: str,
        answered: bool,
        score: float = 0.0,
        answer: str = "",
        right: str = "",
        missing: str = "";
}

obj ReviewNext {
    has name: str,
        mastery: float,
        due: float;
}

obj QuizView {
    has id: str,
        started: float,
        finished: float,
        score: float,
        questions: list[QuestionView],
        review_next: list[ReviewNext];
}

obj QuizSummary {
    has id: str,
        finished: float,
        score: float,
        questions: int;
}

obj QuizHome {
    has concepts: int,
        due: int,
        next_due: float,
        current: QuizView | None,
        past: list[QuizSummary];
}

obj Citation {
    has number: int,
        note_id: str,
        title: str;
}

obj ExchangeView {
    has id: str,
        question: str,
        answer: str,
        asked: float,
        citations: list[Citation];
}

obj ChatView {
    has notes: int,
        starters: list[str],
        exchanges: list[ExchangeView];
}

enum PieceKind {
    START,
    TEXT,
    DONE,
    PROBLEM,
}

obj Piece {
    has kind: PieceKind,
        text: str = "",
        exchange: ExchangeView | None = None;
}

obj ConceptProgress {
    has id: str,
        name: str,
        mastery: float,
        reviews: int,
        due: float;
}

obj QuizDay {
    has day: int,
        quizzes: int,
        score: float;
}

obj SummaryView {
    has written: float,
        strong: str,
        weak: str,
        plan: list[str],
        newer: int;
}

obj ProgressView {
    has concepts: list[ConceptProgress],
        mastery: float,
        due: int,
        quizzes: int,
        streak: int,
        today: bool,
        days: list[QuizDay],
        summary: SummaryView | None;
}
