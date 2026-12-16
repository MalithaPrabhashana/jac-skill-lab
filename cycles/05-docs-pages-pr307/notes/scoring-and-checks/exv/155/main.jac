class Labels {
    has tag: int = 0;
}

def label(target: Labels, name: str) {
    setattr(target, name, 1);
}

with entry {
    l = Labels();
    label(l, "tag");
    print(l.tag);
}
