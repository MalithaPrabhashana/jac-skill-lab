enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

enum NoteStatus {
    UNREAD,
    READY,
    FAILED,
}

enum LinkKind {
    PREREQUISITE,
    PART,
    RELATED,
}

enum QuestionKind {
    CHOICE,
    SHORT,
}

enum Stage {
    QUEUED,
    READING,
    CONCEPTS,
    LINKS,
    DONE,
    FAILED,
}

enum PieceKind {
    TEXT,
    DONE,
    PROBLEM,
}

obj CourseCard {
    has id: str,
        name: str,
        notes: int,
        concepts: int,
        due: int,
        mastery: float;
}

obj Overview {
    has streak: int,
        courses: list[CourseCard];
}

obj NoteCard {
    has id: str,
        title: str,
        status: NoteStatus,
        problem: str,
        concepts: int,
        added: float,
        file: File;
}

obj NoteText {
    has title: str,
        text: str,
        file: File;
}

obj Progress {
    has note_id: str,
        stage: Stage,
        detail: str = "",
        share: float = 0.0;
}

obj SourceCard {
    has note_id: str,
        title: str,
        passage: str;
}

obj ConceptCard {
    has id: str,
        name: str,
        definition: str,
        difficulty: Difficulty,
        mastery: float,
        attempts: int,
        due: float,
        sources: list[SourceCard];
}

obj LinkCard {
    has source: str,
        target: str,
        kind: LinkKind;
}

obj CourseMap {
    has concepts: list[ConceptCard],
        links: list[LinkCard];
}

obj Suggestion {
    has source: str,
        target: str,
        kind: LinkKind,
        why: str;
}

obj SuggestionReply {
    has found: list[Suggestion] = [],
        problem: str = "";
}

obj QuestionCard {
    has id: str,
        concept: str,
        kind: QuestionKind,
        prompt: str,
        options: list[str],
        answered: bool,
        choice: int,
        reply: str,
        score: float,
        correct: int,
        expected: str,
        went_right: str,
        went_missing: str;
}

obj QuizCard {
    has id: str,
        started: float,
        finished: float,
        score: float,
        questions: list[QuestionCard],
        review_next: list[ConceptCard];
}

obj QuizReply {
    has quiz: QuizCard | None = None,
        problem: str = "";
}

obj QuizLine {
    has id: str,
        finished: float,
        score: float,
        questions: int;
}

obj QuizDesk {
    has concepts: int,
        due: int,
        next_due: float,
        current: QuizCard | None,
        past: list[QuizLine];
}

obj Cite {
    has number: int,
        note_id: str,
        title: str;
}

obj TurnCard {
    has id: str,
        question: str,
        answer: str,
        cites: list[Cite],
        asked: float;
}

obj Piece {
    has kind: PieceKind,
        text: str = "",
        turn: TurnCard | None = None;
}

obj DayBar {
    has day: int,
        quizzes: int,
        score: float;
}

obj WeekCard {
    has written: float,
        headline: str,
        strong: list[str],
        weak: list[str],
        next_steps: list[str];
}

obj WeekReply {
    has week: WeekCard | None = None,
        problem: str = "";
}

obj ProgressBoard {
    has mastery: float,
        streak: int,
        quizzes: int,
        answers: int,
        days: list[DayBar],
        concepts: list[ConceptCard],
        week: WeekCard | None;
}

sem Difficulty.EASY = "A term or fact a beginner takes in at once.";
sem Difficulty.MEDIUM = "Takes some background or a few steps to understand.";
sem Difficulty.HARD = "Abstract, has many steps, or builds on several other ideas.";
sem LinkKind.PREREQUISITE = "The source has to be understood before the target.";
sem LinkKind.PART = "The source is a part, a stage or a kind of the target.";
sem LinkKind.RELATED = "The two are often compared, confused or used together, and neither of the "
    "others fits.";
sem QuestionKind.CHOICE = "Multiple choice, with four options.";
sem QuestionKind.SHORT = "Answered in the student's own words, in one to three sentences.";
