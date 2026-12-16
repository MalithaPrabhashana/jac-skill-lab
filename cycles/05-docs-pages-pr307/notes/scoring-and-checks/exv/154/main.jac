# expect: E5122
def label(items: list[int], name: str) {
    setattr(items, name, 1);
}

with entry {
    label([1, 2], "tag");
}
