import time;
import from stdjac { RemoteRejected, remove }

node Course {
    has name: str,
        made: float;
}

node Note {
    has title: str,
        file: File,
        added: float,
        text: str = "",
        parts_done: int = 0,
        status: NoteStatus = NoteStatus.UNREAD,
        problem: str = "";
}

node Concept {
    has name: str,
        definition: str,
        difficulty: Difficulty,
        schedule: Schedule,
        attempts: int = 0;
}

node Quiz {
    has started: float,
        finished: float = 0.0;
}

node Question {
    has concept: str,
        kind: QuestionKind,
        prompt: str,
        options: list[str],
        correct: int,
        expected: str,
        grounds: list[str],
        answered: float = 0.0,
        choice: int = -1,
        reply: str = "",
        score: float = 0.0,
        went_right: str = "",
        went_missing: str = "";
}

node Turn {
    has question: str,
        asked: float,
        answer: str = "",
        cites: list[Cite] = [];
}

node Week {
    has card: WeekCard;
}

edge Takes: Root --> Course {}

edge HasNote: Course --> Note {}

edge HasConcept: Course --> Concept {}

edge HasQuiz: Course --> Quiz {}

edge HasTurn: Course --> Turn {}

edge HasWeek: Course --> Week {}

edge Asks: Quiz --> Question {}

edge About: Question --> Concept {}

edge Mentions: Note --> Concept {
    has passage: str;
}

edge Linked: Concept --> Concept {
    has kind: LinkKind;
}

walker Foundations {
    has found: list[Concept] = [],
        seen: set[str] = set();

    can climb with Concept entry;
}

def my_course(id: str) -> Course;

def note_in(course: Course, id: str) -> Note;

def concept_in(course: Course, id: str) -> Concept;

def concept_card(c: Concept) -> ConceptCard;

def mastery_of(course: Course) -> float;

def due_in(course: Course, now: float) -> list[Concept];

def weakest_first(concepts: list[Concept]) -> list[Concept];

def answers_in(course: Course) -> list[Question];

def my_streak(offset: int) -> int;

def merge(
    course: Course,
    note: Note,
    name: str,
    definition: str,
    difficulty: Difficulty,
    passage: str,
    same_as: str,
) -> Concept;

def link(source: Concept, target: Concept, kind: LinkKind) -> bool;

def links_of(course: Course) -> list[LinkCard];

def forget_note(note: Note);

def forget_course(course: Course);
