node Course {
    has name: str,
        created: float;
}

node Note {
    has title: str,
        file: File,
        added: float,
        text: str = "",
        stage: Stage = Stage.WAITING,
        progress: float = 0.0,
        error: str = "";
}

edge Studies: Root --> Course {}

edge HasNote: Course --> Note {}

node Concept {
    has name: str,
        definition: str,
        difficulty: Difficulty,
        mastery: float = 0.0,
        box: int = 0,
        reviews: int = 0,
        reviewed: float = 0.0,
        due: float = 0.0;
}

edge HasConcept: Course --> Concept {}

edge Mentions: Note --> Concept {
    has quote: str;
}

edge Relates: Concept --> Concept {
    has kind: Relation,
        why: str;
}

node Quiz {
    has started: float,
        finished: float = 0.0,
        score: float = 0.0;
}

node Question {
    has concept: str,
        prompt: str,
        choices: list[str],
        answer: str,
        explanation: str,
        given: str = "",
        answered: bool = False,
        score: float = 0.0,
        right: str = "",
        missing: str = "";
}

edge HasQuiz: Course --> Quiz {}

edge Asks: Quiz --> Question {}

edge Tests: Question --> Concept {}

node Exchange {
    has question: str,
        asked: float,
        answer: str = "";
}

edge Asked: Course --> Exchange {}

edge Cites: Exchange --> Note {
    has number: int;
}

node Summary {
    has written: float,
        strong: str,
        weak: str,
        plan: list[str];
}

edge HasSummary: Course --> Summary {}
