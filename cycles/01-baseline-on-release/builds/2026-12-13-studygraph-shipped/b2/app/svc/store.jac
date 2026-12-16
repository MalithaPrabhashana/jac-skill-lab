import time;
import from stdjac { RemoteRejected }

node Course {
    has name: str,
        created: float,
        ideas: list[LinkView] = [],
        summary: SummaryView | None = None;
}

node Note {
    has title: str,
        kind: str,
        created: float,
        source: File | None = None,
        text: str = "",
        status: NoteStatus = NoteStatus.WORKING,
        stage: str = "Waiting to start",
        progress: float = 0.0,
        error: str = "",
        parts_done: int = 0;
}

node Concept {
    has name: str,
        definition: str,
        difficulty: Difficulty,
        created: float,
        mastery: float = 0.0,
        interval: float = 0.0,
        due: float = 0.0,
        attempts: int = 0,
        reviewed: float = 0.0;
}

edge FoundIn: Concept --> Note {
    has quote: str = "";
}

edge Linked: Concept --> Concept {
    has relation: Relation,
        reason: str = "";
}

def concepts_of(c: Course) -> list[Concept];

def concept_named(c: Course, name: str) -> Concept | None;

def links_of(c: Course) -> list[Linked];

def can_link(a: Concept, b: Concept) -> bool;

def courses -> list[Course];

def course_of(id: str) -> Course;

def notes_of(c: Course) -> list[Note];

def note_of(c: Course, id: str) -> Note;

def clean_name(raw: str, what: str, most: int = 80) -> str;

def add_course(name: str) -> Course;

obj Question {
    has concept: str,
        name: str,
        kind: QuestionKind,
        prompt: str,
        choices: list[str],
        answer: str,
        given: str = "",
        score: float = -1.0,
        feedback: str = "",
        answered: float = 0.0;
}

node Quiz {
    has created: float,
        questions: list[Question],
        finished: float = 0.0,
        score: float = 0.0;
}

def quizzes_of(c: Course) -> list[Quiz];

node Turn {
    has question: str,
        created: float,
        answer: str = "",
        cites: list[CiteView] = [],
        covered: bool = True,
        state: TurnState = TurnState.WRITING,
        error: str = "";
}

def turns_of(c: Course) -> list[Turn];
