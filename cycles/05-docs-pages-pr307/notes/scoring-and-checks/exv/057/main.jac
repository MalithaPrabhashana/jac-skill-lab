# expect: E1178, E1098, E1181
node Stop {}

obj Label {}

with entry {
    a = Stop();
    print([Label() -->]);
    print([a ->:Label:->]);
    print([a --> Label()]);
}
