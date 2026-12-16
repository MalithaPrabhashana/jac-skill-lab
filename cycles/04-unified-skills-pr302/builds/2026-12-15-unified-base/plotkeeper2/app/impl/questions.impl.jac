impl Affected.start with Plant entry {
    for p in [here <-:Of:<-] {
        if self.bed_only is None or bed_of(p) == self.bed_only {
            self.seen.add(jid(p));
            self.depth[jid(p)] = 0;
            visit p;
        }
    }
}

impl Affected.spread with Planting entry {
    giver = plant_of(here);
    bed = bed_of(here);
    level = self.depth[jid(here)] + 1;
    for other in plantings_in(bed) {
        kind = plant_of(other);
        if jid(other) not in self.seen and kind != self.removed and helps(giver, kind) {
            self.seen.add(jid(other));
            self.depth[jid(other)] = level;
            self.hits.append(
                Hit(
                    bed=bed.name,
                    plant=kind.name,
                    count=other.count,
                    planted=other.planted,
                    via=giver.name,
                    depth=level,
                ),
            );
            visit other;
        }
    }
}

impl needs_water(today: date) -> list[Due] {
    out: list[Due] = [];
    for b in beds() {
        for p in plantings_in(b) {
            if p.planted > today {
                continue;
            }
            kind = plant_of(p);
            if p.watered is None {
                out.append(
                    Due(bed=b.name, plant=kind.name, count=p.count, last="never watered", late=0)
                );
                continue;
            }
            since = (today - p.watered).days;
            if since >= kind.water_every {
                out.append(
                    Due(
                        bed=b.name,
                        plant=kind.name,
                        count=p.count,
                        last=f"last watered {since} day(s) ago",
                        late=since - kind.water_every,
                    ),
                );
            }
        }
    }
    return out;
}

impl ready_to_harvest(today: date) -> list[Ready] {
    out: list[Ready] = [];
    for b in beds() {
        for p in plantings_in(b) {
            kind = plant_of(p);
            grown = (today - p.planted).days;
            if grown >= kind.harvest_after {
                out.append(
                    Ready(
                        bed=b.name,
                        plant=kind.name,
                        count=p.count,
                        planted=p.planted,
                        days=grown - kind.harvest_after,
                    ),
                );
            }
        }
    }
    return out;
}

impl plan_bed(bed_name: str) -> BedPlan {
    bed = find_bed(bed_name);
    there = plants_in(bed);
    fits: list[Fit] = [];
    blocked: list[Blocked] = [];
    for kind in plants() {
        bad: list[str] = [];
        good: list[str] = [];
        for other in there {
            if other == kind {
                continue;
            }
            if harms(kind, other) {
                bad.append(f"harms {other.name}");
            }
            if harms(other, kind) {
                bad.append(f"is harmed by {other.name}");
            }
            if helps(kind, other) {
                good.append(f"helps {other.name}");
            }
            if helps(other, kind) {
                good.append(f"is helped by {other.name}");
            }
        }
        if bad {
            blocked.append(Blocked(plant=kind.name, why=bad));
        } else {
            fits.append(Fit(plant=kind.name, score=len(good), why=good, present=kind in there));
        }
    }
    fits.sort(key=lambda (f: Fit) -> int { -f.score });
    return BedPlan(bed=bed.name, room=room_left(bed), fits=fits, blocked=blocked);
}

impl affected_by(name: str, bed_name: str = "") -> list[Hit] {
    kind = find_plant(name);
    only: Bed | None = None;
    if bed_name != "" {
        only = find_bed(bed_name);
    }
    walk = kind spawn Affected(removed=kind, bed_only=only);
    return walk.hits;
}

impl describe_water(today: date) -> str {
    due = needs_water(today);
    if not due {
        return f"Nothing needs water on {today.isoformat()}.";
    }
    lines = [f"Needs water on {today.isoformat()}:"];
    for d in due {
        late = f", {d.late} day(s) late" if d.late > 0 else "";
        lines.append(f"  {d.bed}: {d.count} x {d.plant} ({d.last}{late})");
    }
    return "\n".join(lines);
}

impl describe_harvest(today: date) -> str {
    ready = ready_to_harvest(today);
    if not ready {
        return f"Nothing is ready to harvest on {today.isoformat()}.";
    }
    lines = [f"Ready to harvest on {today.isoformat()}:"];
    for r in ready {
        since = "ready today" if r.days == 0 else f"ready for {r.days} day(s)";
        lines.append(
            f"  {r.bed}: {r.count} x {r.plant}, planted {r.planted.isoformat()} ({since})"
        );
    }
    return "\n".join(lines);
}

impl describe_fits(bed_name: str) -> str {
    plan = plan_bed(bed_name);
    lines: list[str] = [];
    if plan.room <= 0 {
        lines.append(f"{plan.bed} is full: take something out first. Were there room:");
    } else {
        lines.append(f"{plan.bed} has room for {plan.room} more.");
    }
    good = [f for f in plan.fits if f.score > 0];
    plain = [f for f in plan.fits if f.score == 0];
    if good {
        lines.append("Good companions here:");
        for f in good {
            mark = " (already here)" if f.present else "";
            lines.append(f"  {f.plant}{mark}: {', '.join(f.why)}");
        }
    }
    if plain {
        lines.append(
            "Also fine: "
                + ", ".join([f.plant + (" (already here)" if f.present else "") for f in plain]),
        );
    }
    if plan.blocked {
        lines.append("Keep out:");
        for b in plan.blocked {
            lines.append(f"  {b.plant}: {', '.join(b.why)}");
        }
    }
    return "\n".join(lines);
}

impl describe_affected(name: str, bed_name: str = "") -> str {
    kind = find_plant(name);
    hits = affected_by(name, bed_name);
    where = f" from {find_bed(bed_name).name}" if bed_name else "";
    if not hits {
        return f"Removing {kind.name}{where} affects no other planting.";
    }
    lines = [f"Removing {kind.name}{where} affects {len(hits)} planting(s):"];
    for h in hits {
        lines.append(
            f"  {h.bed}: {h.count} x {h.plant}, planted {h.planted.isoformat()} (helped by {h.via})"
        );
    }
    return "\n".join(lines);
}
