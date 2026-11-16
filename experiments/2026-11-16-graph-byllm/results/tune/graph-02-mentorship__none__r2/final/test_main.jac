import from main { Person, Mentors, mentees_since, lineage_size, retire }

with entry {
    ann = Person(name="Ann");
    ben = Person(name="Ben");
    cal = Person(name="Cal");
    ann +>:Mentors:since=2019:+> ben;
    ben +>:Mentors:since=2021:+> cal;

    print("mentees_since(ann, 2019):", mentees_since(ann, 2019));
    print("mentees_since(ann, 2020):", mentees_since(ann, 2020));
    print("lineage_size(ann):", lineage_size(ann));

    # diamond + inactive edge + multiple mentors
    dave = Person(name="Dave");
    eve = Person(name="Eve");
    frank = Person(name="Frank");
    dave +>:Mentors:since=2018:+> eve;
    dave +>:Mentors:since=2018, active=False:+> frank;
    eve +>:Mentors:since=2020:+> frank;

    print("mentees_since(dave, 2000) [frank inactive]:", mentees_since(dave, 2000));
    print("lineage_size(dave):", lineage_size(dave));

    # retire
    n_deleted = retire(dave);
    print("retired count:", n_deleted);
    print("dave outgoing after retire:", mentees_since(dave, 0));
    print("eve still mentors frank:", mentees_since(eve, 0));
    print("lineage_size(eve) after dave retire:", lineage_size(eve));
}
