import from jaclang.comptime { inline, noinline, cold, align }

@inline
def dot3(a: list[float], b: list[float]) -> float {
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
}

@noinline
@align(64)
def spread(x: int) -> int {
    return x * 3 + 1;
}

@cold
def rare(why: str) -> str {
    return "rare: " + why;
}

with entry {
    print(dot3([1.0, 2.0, 3.0], [4.0, 5.0, 6.0]), spread(4), rare("never"));
}
