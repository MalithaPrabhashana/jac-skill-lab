import from main { Person, Mentors, mentees_since, lineage_size, retire }

test "mentees since includes the boundary year" {
    a = Person(name="Ann");
    b = Person(name="Ben");
    c = Person(name="Cal");
    d = Person(name="Dee");
    a +>:Mentors(since=2018):+> b;
    a +>:Mentors(since=2020):+> c;
    a +>:Mentors(since=2023):+> d;
    assert mentees_since(a, 2020) == ["Cal", "Dee"];
}

test "mentees since is sorted and skips inactive" {
    a = Person(name="Ann");
    z = Person(name="Zed");
    m = Person(name="Max");
    x = Person(name="Ida");
    a +>:Mentors(since=2021):+> z;
    a +>:Mentors(since=2022):+> m;
    a +>:Mentors(since=2022, active=False):+> x;
    assert mentees_since(a, 2000) == ["Max", "Zed"];
}

test "mentees since is direct only" {
    a = Person(name="Ann");
    b = Person(name="Ben");
    c = Person(name="Cal");
    a +>:Mentors(since=2020):+> b;
    b +>:Mentors(since=2021):+> c;
    assert mentees_since(a, 2000) == ["Ben"];
}

test "lineage of a chain" {
    a = Person(name="Ann");
    b = Person(name="Ben");
    c = Person(name="Cal");
    a +>:Mentors(since=2019):+> b;
    b +>:Mentors(since=2021):+> c;
    assert lineage_size(a) == {"Ann": 2, "Ben": 1, "Cal": 0};
}

test "lineage of a person with no mentees" {
    a = Person(name="Ann");
    assert lineage_size(a) == {"Ann": 0};
}

test "lineage counts a shared mentee once" {
    a = Person(name="Ann");
    b = Person(name="Ben");
    c = Person(name="Cal");
    d = Person(name="Dee");
    e = Person(name="Eve");
    a +>:Mentors(since=2019):+> b;
    a +>:Mentors(since=2019):+> c;
    b +>:Mentors(since=2020):+> d;
    c +>:Mentors(since=2020):+> d;
    d +>:Mentors(since=2022):+> e;
    assert lineage_size(a) == {"Ann": 4, "Ben": 2, "Cal": 2, "Dee": 1, "Eve": 0};
}

test "lineage ignores inactive edges" {
    a = Person(name="Ann");
    b = Person(name="Ben");
    c = Person(name="Cal");
    a +>:Mentors(since=2019):+> b;
    a +>:Mentors(since=2019, active=False):+> c;
    assert lineage_size(a) == {"Ann": 1, "Ben": 0};
}

test "lineage follows edges outward only" {
    a = Person(name="Ann");
    b = Person(name="Ben");
    c = Person(name="Cal");
    a +>:Mentors(since=2019):+> b;
    c +>:Mentors(since=2019):+> b;
    assert lineage_size(b) == {"Ben": 0};
}

test "retire deletes outgoing edges of any status" {
    a = Person(name="Ann");
    b = Person(name="Ben");
    c = Person(name="Cal");
    a +>:Mentors(since=2019):+> b;
    a +>:Mentors(since=2020, active=False):+> c;
    assert retire(a) == 2;
    assert len([edge a ->:Mentors:->]) == 0;
}

test "retire keeps incoming edges and people" {
    m = Person(name="Moe");
    a = Person(name="Ann");
    b = Person(name="Ben");
    m +>:Mentors(since=2015):+> a;
    a +>:Mentors(since=2019):+> b;
    assert retire(a) == 1;
    assert [p.name for p in [m ->:Mentors:->]] == ["Ann"];
    assert b.name == "Ben";
    assert lineage_size(m) == {"Moe": 1, "Ann": 0};
}

test "retire on a person with no mentees" {
    a = Person(name="Ann");
    assert retire(a) == 0;
}
