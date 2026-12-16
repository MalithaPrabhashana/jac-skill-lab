node Stop {
    has name: str;

    can greet with Bus entry {
        print("  Stop.greet at", self.name);
    }
}

walker Bus {
    can arrive with Stop entry {
        print("Bus.arrive at", here.name);
        report here.name;
        if here.name == "b" {
            skip;
        }
        visit [-->];
    }
}

walker Express(Bus) {
    can arrive with Stop entry {
        print("Express.arrive at", here.name);
    }
}

with entry {
    a = Stop(name="a");
    b = Stop(name="b");
    a <++> b;
    print(len([edge a <-->]), [s.name for s in [b --> [?:Stop]]]);
    w = a spawn Express();
    print(w.reports);
    a spawn w;
    print(w.reports);
}
