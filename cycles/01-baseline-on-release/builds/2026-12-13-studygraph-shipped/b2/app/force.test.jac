test "no two concepts are placed on top of each other" {
    pairs = [(0, i) for i in range(1, 30)];
    spots = place(30, pairs);
    assert len(spots) == 30;
    for i in range(30) {
        for j in range(i + 1, 30) {
            assert math.hypot(spots[i].x - spots[j].x, spots[i].y - spots[j].y)
                > 25.0, f"{i} and {j} overlap";
        }
    }
    assert place(0, []) == [];
}

test "a map that can be drawn without crossings is" {
    pairs = [
        (0, 1),
        (0, 2),
        (0, 3),
        (3, 4),
        (4, 5),
        (5, 6),
        (1, 7),
        (7, 8),
        (2, 9),
        (9, 10),
        (6, 11),
    ];
    assert crossings(place(12, pairs), pairs) == 0;
}
