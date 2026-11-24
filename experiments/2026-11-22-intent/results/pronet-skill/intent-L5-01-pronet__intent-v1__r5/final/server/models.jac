node Person {
    has name: str,
        headline: str = "",
        skills: list[str] = [],
        company: str = "",
        title: str = "";
}

node Post {
    has text: str,
        created_at: int,
        created_at_display: str;
}

node Job {
    has title: str,
        company: str,
        description: str = "",
        skills: list[str] = [];
}

edge Connected: Person --> Person {}
edge Authored: Person --> Post {}
