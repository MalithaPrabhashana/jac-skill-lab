node Stop {
    has name: str;
}

node Depot {
    has bays: int = 0;
}

def names(stops: list[Stop]) -> list[str] {
    return [s.name for s in stops];
}

with entry {
    a = Stop(name="a");
    a ++> Stop(name="b");
    a ++> Depot(bays=4);
    print(type([a -->][1]).__name__);
    print(names([a -->][?:Stop]), [d.bays for d in [a -->][?:Depot]]);
    try {
        print(names([a -->]));
    } except TypeError as e {
        print("TypeError:", e);
    }
}
