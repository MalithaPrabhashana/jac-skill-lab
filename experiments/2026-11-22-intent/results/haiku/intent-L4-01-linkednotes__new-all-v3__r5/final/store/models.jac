node Note {
    has title: str,
        text: str,
        created: int;
}

edge LinkedTo: Note --> Note {}

walker RelatedNotes {
    has seen: list[Note] = [],
        related: list[Note] = [];

    can start with Note entry {
        self.seen.append(here);
        self.related.append(here);
        visit [here -->][?:Note];
        visit [here <--][?:Note];
    }

    can step with Note entry {
        if here not in self.seen {
            self.seen.append(here);
            self.related.append(here);
            visit [here -->][?:Note];
            visit [here <--][?:Note];
        }
    }
}
