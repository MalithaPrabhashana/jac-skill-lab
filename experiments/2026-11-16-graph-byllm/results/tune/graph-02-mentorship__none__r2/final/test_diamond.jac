import from main { Person, Mentors, mentees_since, lineage_size, retire }

with entry {
    x = Person(name="X");
    a = Person(name="A");
    b = Person(name="B");
    c = Person(name="C");
    x +>:Mentors:since=2000:+> a;
    x +>:Mentors:since=2000:+> b;
    a +>:Mentors:since=2000:+> c;
    b +>:Mentors:since=2000:+> c;

    print("lineage_size(x):", lineage_size(x));
    print("retire(x):", retire(x));
    print("retire(x) again:", retire(x));
    print("mentees_since(x, 1999):", mentees_since(x, 1999));
}
