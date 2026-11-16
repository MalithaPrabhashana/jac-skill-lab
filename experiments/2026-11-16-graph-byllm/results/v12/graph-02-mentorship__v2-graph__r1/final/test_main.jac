import from main { Person, Mentors, mentees_since, lineage_size, retire }

with entry:__main__ {
    ann = Person(name="Ann");
    ben = Person(name="Ben");
    cal = Person(name="Cal");
    dax = Person(name="Dax");

    ann +>:Mentors(since=2019):+> ben;
    ben +>:Mentors(since=2021):+> cal;
    ann +>:Mentors(since=2015):+> dax;
    dax +>:Mentors(since=2020, active=False):+> cal;

    print(mentees_since(ann, 2019));
    print(mentees_since(ann, 2016));
    print(lineage_size(ann));
    print(lineage_size(cal));

    n = retire(ann);
    print(n);
    print(mentees_since(ann, 2000));
    print(lineage_size(ben));
}
