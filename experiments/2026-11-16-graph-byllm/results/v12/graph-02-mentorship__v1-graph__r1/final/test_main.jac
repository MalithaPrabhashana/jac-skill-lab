import from main { Person, Mentors, mentees_since, lineage_size, retire }

test {
    ann = Person(name="Ann");
    ben = Person(name="Ben");
    cal = Person(name="Cal");

    ann +>:Mentors(since=2019):+> ben;
    ben +>:Mentors(since=2021):+> cal;

    assert mentees_since(ann, 2019) == ["Ben"];
    assert mentees_since(ann, 2020) == [];

    sizes = lineage_size(ann);
    assert sizes == {"Ann": 2, "Ben": 1, "Cal": 0};
}

test {
    a = Person(name="A");
    b = Person(name="B");
    c = Person(name="C");
    d = Person(name="D");

    a +>:Mentors(since=2000):+> b;
    a +>:Mentors(since=2001):+> c;
    b +>:Mentors(since=2002):+> d;
    c +>:Mentors(since=2003):+> d;

    sizes = lineage_size(a);
    assert sizes == {"A": 3, "B": 1, "C": 1, "D": 0};
}

test {
    x = Person(name="X");
    y = Person(name="Y");
    z = Person(name="Z");

    x +>:Mentors(since=2010, active=True):+> y;
    x +>:Mentors(since=2015, active=False):+> z;

    assert mentees_since(x, 2000) == ["Y"];

    sizes = lineage_size(x);
    assert sizes == {"X": 1, "Y": 0};
}

test {
    p = Person(name="P");
    q = Person(name="Q");
    r = Person(name="R");

    p +>:Mentors(since=2018):+> q;
    p +>:Mentors(since=2019, active=False):+> r;
    q +>:Mentors(since=2020):+> p;

    removed = retire(p);
    assert removed == 2;

    assert mentees_since(p, 0) == [];
    assert mentees_since(q, 0) == ["P"];
}
