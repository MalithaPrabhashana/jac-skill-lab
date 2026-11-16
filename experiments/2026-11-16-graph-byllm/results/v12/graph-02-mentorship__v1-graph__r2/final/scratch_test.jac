import from main { Person, Mentors, mentees_since, lineage_size, retire }

with entry {
    ann = Person(name="Ann");
    ben = Person(name="Ben");
    cal = Person(name="Cal");
    dan = Person(name="Dan");

    ann +>:Mentors(since=2019):+> ben;
    ben +>:Mentors(since=2021):+> cal;
    ann +>:Mentors(since=2015, active=False):+> dan;

    print(mentees_since(ann, 2019));
    print(mentees_since(ann, 2020));
    print(lineage_size(ann));

    n = retire(ben);
    print(n);
    print(lineage_size(ann));
}
