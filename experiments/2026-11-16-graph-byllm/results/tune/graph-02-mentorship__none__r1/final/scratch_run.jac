include scratch_test;

with entry {
    ann = Person(name="Ann");
    ben = Person(name="Ben");
    cal = Person(name="Cal");
    ann +>:Mentors:since=2019:+> ben;
    ben +>:Mentors:since=2021:+> cal;

    print(lineage_size(ann));
}
