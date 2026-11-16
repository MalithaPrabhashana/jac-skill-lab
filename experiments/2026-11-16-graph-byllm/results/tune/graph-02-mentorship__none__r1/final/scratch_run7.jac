node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

def retire(p: Person) -> int {
    count = len([p ->:Mentors:->]);
    del [p ->:Mentors:->];
    return count;
}

with entry {
    ann = Person(name="Ann");
    ben = Person(name="Ben");
    cal = Person(name="Cal");
    zed = Person(name="Zed");
    ann +>:Mentors:since=2019:+> ben;
    ann +>:Mentors:since=2020, active=False:+> cal;
    zed +>:Mentors:since=2018:+> ann;

    n = retire(ann);
    print(n);
    print(len([ann ->:Mentors:->]));
    print(len([zed ->:Mentors:->]));
    print(ben.name);
    print(cal.name);
}
