import from main { Person, Mentors }

with entry {
    a = Person(name="A");
    b = Person(name="B");
    a +>:Mentors(since=2020):+> b;
    es = [edge a ->:Mentors:->];
    e = es[0];
    print(e);
    print(dir(e));
}
