import from main { Person, Mentors, mentees_since, lineage_size, retire }

with entry:__main__ {
    ann = Person(name="Ann");
    ben = Person(name="Ben");
    cal = Person(name="Cal");
    dee = Person(name="Dee");

    ann +>:Mentors(since=2019):+> ben;
    ben +>:Mentors(since=2021):+> cal;
    ann +>:Mentors(since=2023, active=False):+> dee;

    print(mentees_since(ann, 2019));   # ['Ben']
    print(mentees_since(ann, 2020));   # []
    print(lineage_size(ann));          # {'Ann': 2, 'Ben': 1, 'Cal': 0}

    n = retire(ann);
    print(n);                          # 2
    print(mentees_since(ann, 2000));   # []
    print(lineage_size(ann));          # {'Ann': 0}
}
