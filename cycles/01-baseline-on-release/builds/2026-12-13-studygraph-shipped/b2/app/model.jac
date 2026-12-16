enum NoteStatus {
    WORKING,
    READY,
    FAILED,
}

obj CourseView {
    has id: str,
        name: str,
        created: float,
        notes: int = 0,
        concepts: int = 0,
        due: int = 0,
        mastery: float = 0.0;
}

obj NoteView {
    has id: str,
        title: str,
        kind: str,
        status: NoteStatus,
        stage: str,
        progress: float,
        error: str,
        created: float,
        concepts: int = 0,
        chars: int = 0,
        file: File | None = None;
}

obj NoteDetail {
    has note: NoteView,
        text: str;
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

enum Band {
    WEAK,
    LEARNING,
    STRONG,
}

obj SourceView {
    has id: str,
        title: str,
        quote: str;
}

obj ConceptView {
    has id: str,
        name: str,
        definition: str,
        difficulty: Difficulty,
        mastery: float,
        band: Band,
        attempts: int,
        due: float,
        sources: list[SourceView];
}

obj LinkView {
    has id: str,
        source: str,
        target: str,
        relation: Relation,
        reason: str;
}

obj GraphView {
    has concepts: list[ConceptView],
        links: list[LinkView],
        ideas: list[LinkView];
}

sem Relation.PREREQUISITE_OF = "The source must be understood before the target";
sem Relation.PART_OF = "The source is a part, a step or a kind of the target";
sem Relation.RELATED_TO = "The two are connected in another way that is worth knowing";

enum QuestionKind {
    CHOICE,
    SHORT,
}

obj QuestionView {
    has concept: str,
        name: str,
        kind: QuestionKind,
        prompt: str,
        choices: list[str],
        answered: bool,
        given: str,
        score: float,
        answer: str,
        feedback: str;
}

obj QuizView {
    has id: str,
        created: float,
        finished: bool,
        score: float,
        questions: list[QuestionView],
        next_up: list[ConceptView];
}

obj QuizBrief {
    has id: str,
        created: float,
        score: float,
        count: int;
}

obj QuizHome {
    has due: int,
        total: int,
        next_due: float,
        active: QuizView | None,
        past: list[QuizBrief];
}

enum TurnState {
    WRITING,
    DONE,
    FAILED,
}

obj CiteView {
    has number: int,
        id: str,
        title: str;
}

obj TurnView {
    has id: str,
        question: str,
        answer: str,
        cites: list[CiteView],
        covered: bool,
        state: TurnState,
        error: str,
        created: float;
}

obj TutorPiece {
    has text: str = "",
        turn: TurnView | None = None;
}

obj DayView {
    has start: float,
        quizzes: int,
        score: float;
}

obj SummaryView {
    has created: float,
        overview: str,
        strong: list[str],
        weak: list[str],
        study_next: list[str];
}

obj ProgressView {
    has streak: int,
        studied_today: bool,
        quizzes: int,
        mastery: float,
        days: list[DayView],
        concepts: list[ConceptView],
        courses: list[CourseView],
        summary: SummaryView | None;
}
