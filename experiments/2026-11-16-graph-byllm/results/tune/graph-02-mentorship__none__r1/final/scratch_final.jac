include main;

with entry {
    ann = Person(name="Ann");
    ben = Person(name="Ben");
    cal = Person(name="Cal");
    ann +>:Mentors:since=2019:+> ben;
    ben +>:Mentors:since=2021:+> cal;

    print(mentees_since(ann, 2019));
    print(lineage_size(ann));

    dee = Person(name="Dee");
    ann +>:Mentors:since=2015, active=False:+> dee;
    print(mentees_since(ann, 2015));
    print(mentees_since(ann, 2019));

    n = retire(ann);
    print(n);
    print(mentees_since(ann, 2000));
    print(ben.name, cal.name, dee.name);

    eve = Person(name="Eve");
    eve +>:Mentors:since=2010:+> ann;
    print(len([eve ->:Mentors:->]));
}
