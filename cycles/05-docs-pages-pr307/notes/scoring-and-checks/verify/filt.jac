node P {
    has name: str;
}

edge W: P --> P {
    has role: str,
        n: int;
}

with entry {
    a = P(name="a");
    b = P(name="b");
    c = P(name="c");
    a +>:W(role="lead", n=1):+> b;
    a +>:W(role="help", n=2):+> c;
    print([x.name for x in [a ->:W:role == "lead", n == 1:->]]);
}
