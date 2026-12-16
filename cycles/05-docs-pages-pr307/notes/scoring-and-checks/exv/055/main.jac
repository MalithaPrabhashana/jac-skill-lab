# expect: E1030
node Stop {
    has name: str;
}

with entry {
    a = Stop(name="a");
    a ++> Stop(name="b");
    print([a -->][0].name);
}
