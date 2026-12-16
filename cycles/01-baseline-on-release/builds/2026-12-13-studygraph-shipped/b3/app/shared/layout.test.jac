test "no two concepts cover each other's labels" {
    for count in [1, 2, 12, 40] {
        spots = arrange(count, [(0, i) for i in range(1, count)]);
        assert len(spots) == count;
        for i in range(count) {
            for j in range(i + 1, count) {
                (dx, dy) = (abs(spots[i].x - spots[j].x), abs(spots[i].y - spots[j].y));
                assert dx >= WIDE - 2.0 or dy >= TALL - 2.0, f"{count}: {i} and {j} at {dx}, {dy}";
            }
        }
    }
    assert arrange(0, []) == [];
}

test "linked concepts sit closer than unlinked ones" {
    spots = arrange(6, [(0, 1), (1, 2), (3, 4), (4, 5)]);
    def gap(a: int, b: int) -> float {
        return math.hypot(spots[a].x - spots[b].x, spots[a].y - spots[b].y);
    }
    joined = [gap(a, b) for (a, b) in [(0, 1), (1, 2), (3, 4), (4, 5)]];
    apart = [gap(a, b) for a in [0, 1, 2] for b in [3, 4, 5]];
    assert sum(joined) / 4.0 < sum(apart) / 9.0, f"{joined} {apart}";
}

test "long names break into two lines" {
    assert two_lines("Osmosis", 16) == ["Osmosis"];
    assert two_lines("Electron transport chain", 18) == ["Electron transport", "chain"];
    assert two_lines("Deinstitutionalisation", 10) == ["Deinstitu…"];
}
