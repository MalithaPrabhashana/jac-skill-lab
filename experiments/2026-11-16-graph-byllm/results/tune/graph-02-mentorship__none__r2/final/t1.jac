node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

def mentees_since(p: Person, year: int) -> list[str] {
    result: list[str] = [];
    for m in [p ->:Mentors:active, since >= year:->] {
        result.append(m.name);
    }
    return result;
}
