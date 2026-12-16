import from jaclang.comptime { fast_math }

@fast_math("reassoc", "contract")
def total(xs: list[float]) -> float {
    s = 0.0;
    for x in xs {
        s += x;
    }
    return s;
}

with entry {
    print(total([1.0, 2.0, 3.5]));
}
