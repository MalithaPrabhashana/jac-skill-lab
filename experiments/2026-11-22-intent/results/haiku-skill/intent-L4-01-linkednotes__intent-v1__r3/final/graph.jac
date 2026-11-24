node Note {
    has title: str;
    has content: str;
}

edge Links: Note --> Note {
    has description: str = "";
}

walker RelatedNotes {
    has seen: list[Note] = [];
    has depth: int = 0;
    has max_depth: int = 2;

    can step with Note entry {
        if here in self.seen or self.depth >= self.max_depth { skip; }
        self.seen.append(here);
        self.depth += 1;
        visit [here -->][?:Note];
        visit [here <--][?:Note];
        self.depth -= 1;
    }
}
