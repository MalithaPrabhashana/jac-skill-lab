import from .user { User }

node Note {
    has title: str,
        content: str,
        created_at: int,
        updated_at: int;
}

edge Authored: User --> Note {}
edge LinkedTo: Note --> Note { has description: str = ""; }
