node Person {
    has name: str;
}

edge Mentors: Person --> Person {
    has since: int;
    has active: bool = True;
}

with entry {
    ann = Person(name="Ann");
    ben = Person(name="Ben");
    ann +>:Mentors:since=2019:+> ben;
    x = [ann ->:Mentors:active == True, since >= 2019:->];
    print(x);
    y = [ann ->:Mentors:active == True, since >= 2020:->];
    print(y);
}
