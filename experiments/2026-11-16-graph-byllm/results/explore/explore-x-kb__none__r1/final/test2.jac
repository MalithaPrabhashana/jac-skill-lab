node Topic {
    has name: str;
}

node Doc {
    has title: str;
    has text: str;
}

edge HasDoc: Topic --> Doc {}
edge RelatedTo: Topic --> Topic {}

walker Collector {
    has found: list[str] = [];

    can visit_topic with Topic entry {
        print("visiting", here.name);
        print("all neighbors:", [here -->]);
        related: list[Topic] = [];
        for d in [here -->] {
            if isinstance(d, Doc) {
                self.found.append(d.title);
            } elif isinstance(d, Topic) {
                related.append(d);
            }
        }
        visit related;
    }
}

with entry {
    t1 = Topic(name="A");
    t2 = Topic(name="B");
    d1 = Doc(title="D1", text="hello");
    d2 = Doc(title="D2", text="world");
    t1 +>:HasDoc:+> d1;
    t2 +>:HasDoc:+> d2;
    t1 +>:RelatedTo:+> t2;
    root ++> t1;

    w = Collector() spawn t1;
    print(w.found);
}
