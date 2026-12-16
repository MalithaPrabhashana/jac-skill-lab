node Stop {
    has name: str;
}

edge Line: Stop --> Stop {
    has minutes: int = 0;
}

def names(stops: list[Stop]) -> list[str] {
    return [s.name for s in stops];
}

with entry {
    a = Stop(name="a");
    b = Stop(name="b");
    c = Stop(name="c");
    d = Stop(name="d");
    a ++> c;
    a +>:Line(minutes=3):+> b;
    a +>:Line(minutes=8):+> d;
    a ++> b;
    d ++> a;
    print(names([a -->]), names([a <--]), names([a <-->]));
    print(names([a ->:Line:->]), names([b <-:Line:<-]), names([c <-:Line:<-]));
    print(names([a ->:Line:minutes > 5:->]), names([a ->:Line:minutes > 1, minutes < 5:->]));
    print(len([a -->]), len([edge a -->]));
}
