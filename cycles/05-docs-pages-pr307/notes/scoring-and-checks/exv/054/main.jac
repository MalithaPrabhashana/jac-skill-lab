node Task {
    has title: str,
        owner: str = "",
        hours: int = 0;
}

node Note {
    has text: str;
}

obj Bill {
    has amount: int = 0,
        paid: bool = False;
}

with entry {
    root ++> Task(title="draft", owner="ann", hours=3);
    root ++> Note(text="call bob");
    root ++> Task(title="review", owner="bob", hours=1);
    root ++> Task(title="ship", owner="ann", hours=8);
    who = "ann";
    print([t.title for t in [root -->][?:Task, owner == who]]);
    print([t.title for t in [root --> [?:Task, owner == who, hours > 5]]]);
    print([n.text for n in [root -->][?:Note]], len([root -->][?:Task]));
    bills = [Bill(amount=5), Bill(amount=20, paid=True), Bill(amount=30)];
    print([b.amount for b in bills[?paid == False]], [b.amount for b in bills[?amount in [5, 20]]]);
}
