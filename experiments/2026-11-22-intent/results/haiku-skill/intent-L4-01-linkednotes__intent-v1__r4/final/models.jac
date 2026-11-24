node User {
    has username: str,
        password_hash: str;
}

node Note {
    has title: str,
        content: str,
        created_at: int,
        updated_at: int,
        owner: str;
}

edge Links: Note --> Note {
    has description: str = "";
}
