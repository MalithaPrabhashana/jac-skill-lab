node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

def mentees_since(p: Person, year: int) -> list[str] {
    names: list[str] = [n.name for n in [p ->:Mentors:active == True, since >= year:->]];
    return sorted(names);
}
