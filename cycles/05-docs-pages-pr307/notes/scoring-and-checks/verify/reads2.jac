import from jaclang.comptime { reads }

glob seen: list[str] = [];

"""Helper that changes a global."""
def note(s: str) -> str {
    seen.append(s);
    return s;
}

"""A tool that calls the helper."""
@reads
def tool(s: str) -> str {
    return note(s);
}

with entry {
    print(tool("a"));
}
