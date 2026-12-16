node Step {
    has name: str;
}

walker Plan {
    has order: list[str] = [];

    can at_step with Step entry {
        self.order.append(here.name);
        if here.name == "start" {
            visit [-->];
            visit :0: Step(name="first");
            visit :1: Step(name="second");
            visit :-2: Step(name="before last");
            visit Step(name="last");
        }
    }
}

with entry {
    s = Step(name="start");
    s ++> Step(name="x");
    s ++> Step(name="y");
    print((s spawn Plan()).order);
}
