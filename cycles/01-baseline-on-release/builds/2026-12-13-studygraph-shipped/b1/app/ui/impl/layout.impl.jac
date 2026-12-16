impl arrange(concepts: list[ConceptCard], links: list[LinkCard]) -> dict[str, Spot] {
    sim: any = forceSimulation([{"id": c.id} for c in concepts]);
    pull: any = forceLink([{"source": l.source, "target": l.target} for l in links]);
    pull.id(lambda (n: any) -> str { n.id });
    pull.distance(120);
    sim.force("link", pull);
    sim.force("push", forceManyBody().strength(-520));
    sim.force("apart", forceCollide(58));
    sim.force("x", forceX(0).strength(0.05));
    sim.force("y", forceY(0).strength(0.08));
    sim.stop();
    sim.tick(320);
    spots: dict[str, Spot] = {};
    placed: any = sim.nodes();
    for i in range(placed.length) {
        n: any = placed[i];
        spots[n.id] = Spot(x=float(n.x), y=float(n.y));
    }
    return spots;
}

impl fitting(spots: dict[str, Spot], width: float, height: float) -> View {
    if not spots {
        return View(x=width / 2, y=height / 2, k=1.0);
    }
    xs = [s.x for s in spots.values()];
    ys = [s.y for s in spots.values()];
    wide = max(xs) - min(xs) + 150;
    tall = max(ys) - min(ys) + 210;
    k = max(0.25, min(1.3, width / wide, height / tall));
    return View(
        x=width / 2 - k * (max(xs) + min(xs)) / 2,
        y=height / 2 - k * (max(ys) + min(ys) + 90) / 2,
        k=k,
    );
}

impl label_lines(name: str) -> list[str] {
    lines: list[str] = [];
    for word in name.split() {
        if lines and len(lines[-1]) + len(word) < 17 {
            lines[-1] = lines[-1] + " " + word;
        } else {
            lines.append(word);
        }
    }
    return lines if len(lines) <= 3 else lines[:2] + [lines[2] + "…"];
}
