import from main { Person, Mentors, mentees_since, lineage_size, retire }

with entry:__main__ {
    ann = Person(name="Ann");
    ben = Person(name="Ben");
    cal = Person(name="Cal");
    dee = Person(name="Dee");

    ann +>:Mentors(since=2019):+> ben;
    ben +>:Mentors(since=2021):+> cal;
    ann +>:Mentors(since=2023, active=False):+> dee;

    print(mentees_since(ann, 2019));  # ['Ben']
    print(mentees_since(ann, 2020));  # []
    print(lineage_size(ann));         # {'Ann': 2, 'Ben': 1, 'Cal': 0}

    # diamond test: Eve mentors Fin and Gus, both mentor Hal
    eve = Person(name="Eve");
    fin = Person(name="Fin");
    gus = Person(name="Gus");
    hal = Person(name="Hal");
    eve +>:Mentors(since=2020):+> fin;
    eve +>:Mentors(since=2020):+> gus;
    fin +>:Mentors(since=2020):+> hal;
    gus +>:Mentors(since=2020):+> hal;
    print(lineage_size(eve));  # {'Eve': 3, 'Fin': 1, 'Gus': 1, 'Hal': 0}

    n = retire(ann);
    print(n);  # 2
    print(mentees_since(ann, 2000));  # []
    # ben still mentors cal
    print(mentees_since(ben, 2000));  # ['Cal']
}
