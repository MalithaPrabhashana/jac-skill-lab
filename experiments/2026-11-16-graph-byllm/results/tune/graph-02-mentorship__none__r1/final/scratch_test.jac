node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

walker Collect {
    has names: list[str] = [];

    can start with Person entry {
        self.names.append(here.name);
        visit [here ->:Mentors:active:->];
    }
}

def lineage_size(p: Person) -> dict[str, int] {
    w = Collect();
    w spawn p;
    result: dict[str, int] = {};
    for name in w.names {
        result[name] = 0;
    }
    return result;
}
