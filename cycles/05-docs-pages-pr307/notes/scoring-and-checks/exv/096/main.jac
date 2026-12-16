def peek -> str {
    try {
        return str(late);
    } except NameError as e {
        return f"NameError: {e}";
    }
}

def make -> list[int] {
    seen.append(peek());
    return [1, 2];
}

glob seen: list[str] = [];
glob late: list[int] = make();

with entry {
    print(seen[0]);
    print(peek());
}
