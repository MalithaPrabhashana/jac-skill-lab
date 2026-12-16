# expect: E2018
node Stop {}

edge Link: Stop --> Station {}

with entry {
    print(Stop());
}
