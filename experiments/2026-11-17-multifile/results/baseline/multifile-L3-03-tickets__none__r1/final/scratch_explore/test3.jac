glob counter: int = 0;
glob names: dict[str, int] = {};

def bump -> int {
    counter += 1;
    return counter;
}

def reset {
    counter = 0;
    names.clear();
}

with entry:__main__ {
    print(bump());
    print(bump());
    names["a"] = 1;
    print(names);
    reset();
    print(counter, names);
}
