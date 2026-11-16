import from main { Person, Mentors, mentees_since, lineage_size }

with entry:__main__ {
    ann = Person(name="Ann");
    ben = Person(name="Ben");
    cal = Person(name="Cal");
    ann +>:Mentors(since=2019):+> ben;
    ben +>:Mentors(since=2021):+> cal;
    print(mentees_since(ann, 2019));
    print(lineage_size(ann));
}
