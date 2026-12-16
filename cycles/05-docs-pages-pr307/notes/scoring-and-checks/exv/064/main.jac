# expect: E2102
node Stop {}

edge Link: list[Stop] --> Stop {}

with entry {
    print(Stop());
}
