node Topic {
    has name: str;
}

node Doc {
    has title: str;
    has text: str;
}

edge RelatedTo: Topic --> Topic {}

walker Collector {
    has docs: list[str] = [];

    can start with Topic entry {
        print("at", here.name);
    }
}

with entry {
    t1 = Topic(name="A");
    t2 = Topic(name="B");
    d1 = Doc(title="D1", text="hello");
    t1 ++> d1;
    t1 +>:RelatedTo:+> t2;
    root ++> t1;
    print("ok");
}
