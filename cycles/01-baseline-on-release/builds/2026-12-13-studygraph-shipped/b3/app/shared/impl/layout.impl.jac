impl arrange(count: int, links: list[tuple[int, int]]) -> list[Spot] {
    spots = [
        Spot(
            x=46.0 * math.sqrt(i + 0.5) * math.cos(i * 2.39996),
            y=40.0 * math.sqrt(i + 0.5) * math.sin(i * 2.39996),
        )
        for i in range(count)
    ];
    rounds = 320;
    for turn in range(rounds) {
        heat = 26.0 * (1.0 - turn / rounds) + 0.5;
        push = [Spot(x=0.0, y=0.0) for i in range(count)];
        for i in range(count) {
            for j in range(i + 1, count) {
                dx = spots[i].x - spots[j].x;
                dy = (spots[i].y - spots[j].y) * 1.5;
                far = max(dx * dx + dy * dy, 25.0);
                force = 1000.0 / math.sqrt(far);
                size = math.sqrt(far);
                push[i].x += dx / size * force;
                push[i].y += dy / size * force;
                push[j].x -= dx / size * force;
                push[j].y -= dy / size * force;
            }
            push[i].x -= spots[i].x * 0.055;
            push[i].y -= spots[i].y * 0.13;
        }
        for (a, b) in links {
            dx = spots[b].x - spots[a].x;
            dy = spots[b].y - spots[a].y;
            size = max(math.sqrt(dx * dx + dy * dy), 1.0);
            pull = (size - 95.0) * 0.3;
            push[a].x += dx / size * pull;
            push[a].y += dy / size * pull;
            push[b].x -= dx / size * pull;
            push[b].y -= dy / size * pull;
        }
        for i in range(count) {
            size = max(math.sqrt(push[i].x * push[i].x + push[i].y * push[i].y), 0.01);
            step = min(size, heat);
            spots[i].x += push[i].x / size * step;
            spots[i].y += push[i].y / size * step;
        }
    }
    for turn in range(120) {
        moved = False;
        for i in range(count) {
            for j in range(i + 1, count) {
                dx = spots[j].x - spots[i].x;
                dy = spots[j].y - spots[i].y;
                over_x = WIDE - abs(dx);
                over_y = TALL - abs(dy);
                if over_x <= 0.0 or over_y <= 0.0 {
                    continue;
                }
                moved = True;
                if over_x / WIDE < over_y / TALL {
                    shift = (over_x / 2.0 + 0.5) * (1.0 if dx >= 0.0 else -1.0);
                    spots[i].x -= shift;
                    spots[j].x += shift;
                } else {
                    shift = (over_y / 2.0 + 0.5) * (1.0 if dy >= 0.0 else -1.0);
                    spots[i].y -= shift;
                    spots[j].y += shift;
                }
            }
        }
        if not moved {
            break;
        }
    }
    return spots;
}

impl two_lines(name: str, most: int) -> list[str] {
    if len(name) <= most {
        return [name];
    }
    first = "";
    rest = name.split();
    while rest and len(first) + len(rest[0]) + 1 <= most {
        first = (first + " " + rest[0]).strip();
        rest = rest[1:];
    }
    if not first {
        return [name[:most - 1] + "…"];
    }
    second = " ".join(rest);
    return [first, second if len(second) <= most else second[:most - 1] + "…"];
}
