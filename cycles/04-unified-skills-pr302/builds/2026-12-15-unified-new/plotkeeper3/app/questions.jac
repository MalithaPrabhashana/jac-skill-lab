"""Questions about the garden: what needs water, what is ready, what fits a bed, and what a removal affects."""
import from datetime { date, timedelta }

walker Affected {
    has bed_only: str = "",
        seen: set[str] = set(),
        found: list[Planting] = [],
        why: dict[str, str] = {};

    can from_plant with Plant entry {
        starts: list[Planting] = [];
        for s in plantings_of(here) {
            if not self.bed_only or bed_of(s).name == self.bed_only {
                starts.append(s);
                self.seen.add(jid(s));
            }
        }
        visit starts;
    }

    can from_planting with Planting entry {
        b = bed_of(here);
        source = plant_of(here);
        for helped in [source ->:Helps:->] {
            for other in plantings_in(b) {
                if plant_of(other) == helped and jid(other) not in self.seen {
                    self.seen.add(jid(other));
                    self.found.append(other);
                    self.why[jid(other)] = f"{source.name} #{here.num} helps it";
                    visit other;
                }
            }
        }
    }
}

def last_watered(p: Planting) -> date {
    return date.fromisoformat(p.watered or p.planted);
}

def needs_water(on: date) -> list[Planting] {
    due: list[Planting] = [];
    for p in plantings() {
        if date.fromisoformat(p.planted) > on {
            continue;
        }
        if (on - last_watered(p)).days >= plant_of(p).water_days {
            due.append(p);
        }
    }
    return due;
}

def ready_to_harvest(on: date) -> list[Planting] {
    ready: list[Planting] = [];
    for p in plantings() {
        if date.fromisoformat(p.planted) + timedelta(days=plant_of(p).harvest_days) <= on {
            ready.append(p);
        }
    }
    return ready;
}

def water_lines -> str {
    on = today();
    due = needs_water(on);
    if not due {
        return f"Nothing needs water today ({on.isoformat()}).";
    }
    lines = [f"Needs water today ({on.isoformat()}):"];
    for p in due {
        days = (on - last_watered(p)).days;
        since = "watered" if p.watered else "planted";
        lines.append(
            f"  {describe_planting(p)}: {since} {days} day(s) ago, wants water every {plant_of(p).water_days}"
        );
    }
    return "\n".join(lines);
}

def harvest_lines -> str {
    on = today();
    ready = ready_to_harvest(on);
    if not ready {
        return f"Nothing is ready to harvest today ({on.isoformat()}).";
    }
    lines = [f"Ready to harvest ({on.isoformat()}):"];
    for p in ready {
        since = (on - date.fromisoformat(p.planted)).days;
        lines.append(
            f"  {describe_planting(p)}: {since} days in the ground, ready after {plant_of(p).harvest_days}"
        );
    }
    return "\n".join(lines);
}

def water_due(bed_name: str = "", on: str = "") -> str {
    day = parse_day(on) if on else today();
    picked = needs_water(day);
    if bed_name {
        b = find_bed(bed_name);
        picked = [p for p in picked if bed_of(p) == b];
    }
    if not picked {
        return "Nothing needed water, so nothing was recorded.";
    }
    return record_watering([p.num for p in picked], day.isoformat());
}

def water_bed(bed_name: str, on: str = "") -> str {
    b = find_bed(bed_name);
    picked = plantings_in(b);
    if not picked {
        return f"Bed '{b.name}' is empty: nothing to water.";
    }
    return record_watering([p.num for p in picked], on);
}

def fit_lines(bed_name: str) -> str {
    b = find_bed(bed_name);
    there = plants_in(b);
    free = room(b);
    held = ", ".join([p.name for p in there]) or "nothing";
    head = f"Bed '{b.name}' holds {used(b)} of {b.size} ({held}), room for {free} more.";
    if free == 0 {
        return head + "\nIt is full: nothing more can go in until something comes out.";
    }
    good: list[str] = [];
    fine: list[str] = [];
    bad: list[str] = [];
    for p in plants() {
        harm = conflicts(p, b);
        if harm {
            bad.append(f"{p.name} ({'; '.join(harm)})");
            continue;
        }
        reasons: list[str] = [];
        for other in there {
            if other == p {
                continue;
            }
            if helps(p, other) {
                reasons.append(f"helps {other.name}");
            }
            if helps(other, p) {
                reasons.append(f"helped by {other.name}");
            }
        }
        if reasons {
            good.append(f"{p.name} ({', '.join(reasons)})");
        } else {
            fine.append(p.name);
        }
    }
    lines = [head];
    if good {
        lines.append("Good companions: " + "; ".join(good));
    }
    if fine {
        lines.append(("Also fine: " if there else "Anything fits an empty bed: ") + ", ".join(fine));
    }
    if bad {
        lines.append("Keep out: " + "; ".join(bad));
    }
    return "\n".join(lines);
}

def companion_lines(plant_name: str) -> str {
    p = find_plant(plant_name);
    parts = [
        ("helps", [x.name for x in [p ->:Helps:->]]),
        ("is helped by", [x.name for x in [p <-:Helps:<-]]),
        ("harms", [x.name for x in [p ->:Harms:->]]),
        ("is harmed by", [x.name for x in [p <-:Harms:<-]]),
    ];
    lines = [f"{p.name}:"];
    for (label, names) in parts {
        lines.append(f"  {label}: {', '.join(sorted(names)) or 'nothing known'}");
    }
    return "\n".join(lines);
}

def affected_by(plant_name: str, bed_name: str = "") -> Affected {
    p = find_plant(plant_name);
    only = find_bed(bed_name).name if bed_name else "";
    return p spawn Affected(bed_only=only);
}

def affected_lines(plant_name: str, bed_name: str = "") -> str {
    p = find_plant(plant_name);
    w = affected_by(plant_name, bed_name);
    where = f" from bed '{find_bed(bed_name).name}'" if bed_name else "";
    if not w.seen {
        return f"No {p.name} is planted{where}, so removing it affects nothing.";
    }
    if not w.found {
        return f"Removing {p.name}{where} affects no other planting: it helps nothing planted beside it.";
    }
    lines = [f"Removing {p.name}{where} affects {len(w.found)} planting(s):"];
    for x in w.found {
        lines.append(f"  {describe_planting(x)} ({w.why[jid(x)]})");
    }
    return "\n".join(lines);
}
