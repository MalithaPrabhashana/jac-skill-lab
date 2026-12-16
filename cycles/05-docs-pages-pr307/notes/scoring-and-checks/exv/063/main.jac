# expect: E2086
node Stop {}

edge Link {}

with entry {
    Stop() +>:Link:+> Stop();
}
