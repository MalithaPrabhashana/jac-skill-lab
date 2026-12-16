with entry {
    print(7 / 2, 7 // 2, 2 ** 10, f"{3.14159:.2f}");
    try {
        print(9223372036854775807 + 1);
    } except OverflowError as e {
        print("OverflowError:", e);
    }
    b: u8 = 250;
    print(b +% u8(10), b +| u8(10), "Ada".upper(), "a,b".split(","));
    xs = [3, 1, 2];
    xs.append(4);
    print(sorted(xs), xs[1:3], len({1, 2, 2}), [x * x for x in xs if x > 1]);
    (first, second) = (1, "a");
    ages = {"ann": 31, "bo": 27};
    for (name, age) in ages.items() {
        print(name, age, first, second);
    }
    empty: dict[str, list[int]] = {};
    print(empty, ages.get("cy", 0), {k: v + 1 for (k, v) in ages.items()});
}
