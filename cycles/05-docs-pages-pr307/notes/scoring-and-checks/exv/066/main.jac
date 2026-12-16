# expect: E1177
node Stop {}

edge Link: Stop --> Stop {}

with entry {
    a = Stop();
    a +>:Link:+> Stop();
    e = [edge a ->:Link:->][0];
    print([edge e -->]);
}
