impl settle(count: int, pairs: list[tuple[int, int]], start: int, rounds: int) -> list[Spot] {
    spots = fan(count, pairs, start);
    xs = [s.x for s in spots];
    ys = [s.y for s in spots];
    for r in range(rounds) {
        heat = 30.0 * (1.0 - r / rounds) + 0.5;
        dx = [0.0 for i in range(count)];
        dy = [0.0 for i in range(count)];
        for i in range(count) {
            for j in range(i + 1, count) {
                ax = xs[i] - xs[j];
                ay = ys[i] - ys[j];
                gap = max(ax * ax + ay * ay, 25.0);
                push = 24000.0 / gap;
                far = math.sqrt(gap);
                dx[i] += ax / far * push;
                dy[i] += ay / far * push;
                dx[j] -= ax / far * push;
                dy[j] -= ay / far * push;
            }
            dx[i] -= xs[i] * 0.03;
            dy[i] -= ys[i] * 0.06;
        }
        for (a, b) in pairs {
            lx = xs[b] - xs[a];
            ly = ys[b] - ys[a];
            length = max(math.sqrt(lx * lx + ly * ly), 1.0);
            pull = (length - 120.0) * 0.14;
            dx[a] += lx / length * pull;
            dy[a] += ly / length * pull;
            dx[b] -= lx / length * pull;
            dy[b] -= ly / length * pull;
        }
        for i in range(count) {
            move = math.sqrt(dx[i] * dx[i] + dy[i] * dy[i]);
            if move > heat {
                dx[i] = dx[i] / move * heat;
                dy[i] = dy[i] / move * heat;
            }
            xs[i] += dx[i];
            ys[i] += dy[i];
        }
    }
    return [Spot(x=xs[i], y=ys[i]) for i in range(count)];
}

impl crossings(spots: list[Spot], pairs: list[tuple[int, int]]) -> int {
    def side(a: Spot, b: Spot, c: Spot) -> bool {
        return (b.x - a.x) * (c.y - a.y) > (b.y - a.y) * (c.x - a.x);
    }
    count = 0;
    for m in range(len(pairs)) {
        (a, b) = pairs[m];
        for n in range(m + 1, len(pairs)) {
            (c, d) = pairs[n];
            if a == c or a == d or b == c or b == d {
                continue;
            }
            if side(spots[a], spots[b], spots[c]) != side(spots[a], spots[b], spots[d])
                and side(spots[c], spots[d], spots[a]) != side(spots[c], spots[d], spots[b])
            {
                count += 1;
            }
        }
    }
    return count;
}

impl place(count: int, pairs: list[tuple[int, int]]) -> list[Spot] {
    tries = 10 if count <= 30 else (4 if count <= 60 else 1);
    rounds = 160 if count <= 60 else (110 if count <= 140 else 60);
    best = settle(count, pairs, 0, rounds);
    fewest = crossings(best, pairs);
    for start in range(1, tries) {
        if fewest == 0 {
            break;
        }
        found = settle(count, pairs, start, rounds);
        crossed = crossings(found, pairs);
        if crossed < fewest {
            (best, fewest) = (found, crossed);
        }
    }
    return best;
}

impl fan(count: int, pairs: list[tuple[int, int]], start: int) -> list[Spot] {
    near: list[list[int]] = [[] for i in range(count)];
    for (a, b) in pairs {
        near[a].append(b);
        near[b].append(a);
    }
    ranked = sorted(range(count), key=lambda (i: int) -> int { -len(near[i]) });
    if count > 0 {
        shift = start % count;
        ranked = ranked[shift:] + ranked[:shift];
    }
    parent = [-1 for i in range(count)];
    depth = [-1 for i in range(count)];
    order: list[int] = [];
    tops: list[int] = [];
    for top in ranked {
        if depth[top] >= 0 {
            continue;
        }
        depth[top] = 0 if len(tops) == 0 else 2;
        tops.append(top);
        line = [top];
        while len(line) > 0 {
            i = line.pop(0);
            order.append(i);
            for j in near[i] {
                if depth[j] < 0 {
                    depth[j] = depth[i] + 1;
                    parent[j] = i;
                    line.append(j);
                }
            }
        }
    }
    leaves = [0.0 for i in range(count)];
    for i in reversed(order) {
        leaves[i] = max(leaves[i], 1.0);
        if parent[i] >= 0 {
            leaves[parent[i]] += leaves[i];
        }
    }
    total = max(sum([leaves[t] for t in tops]), 1.0);
    begin = [0.0 for i in range(count)];
    width = [0.0 for i in range(count)];
    used = [0.0 for i in range(count)];
    swept = 0.0;
    spots = [Spot(x=0.0, y=0.0) for i in range(count)];
    for i in order {
        if parent[i] < 0 {
            begin[i] = swept;
            width[i] = 2 * math.pi * leaves[i] / total;
            swept += width[i];
        } else {
            up = parent[i];
            begin[i] = begin[up] + used[up];
            width[i] = width[up] * leaves[i] / leaves[up];
            used[up] += width[i];
        }
        turn = begin[i] + width[i] / 2;
        spots[i] = Spot(x=130.0 * depth[i] * math.cos(turn), y=130.0 * depth[i] * math.sin(turn));
    }
    return spots;
}
