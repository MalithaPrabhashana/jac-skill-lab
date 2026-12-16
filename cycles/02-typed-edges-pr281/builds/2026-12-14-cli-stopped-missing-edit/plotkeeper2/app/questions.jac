"""Questions about the garden: what needs water, what is ready, what fits a bed, and what removing a plant affects."""

obj Fit {
    has plant: str,
        helped_by: list[str] = [],
        helps: list[str] = [];
}

obj BedAdvice {
    has bed: str,
        room: int,
        fits: list[Fit] = [],
        blocked: list[str] = [];
}

obj Affect {
    has planting: Planting,
        helped_by: str;
}

walker Affected {
    has bed: str = "",
        seen: set[str] = set(),
        found: list[Affect] = [];

    can start with Plant entry {
        starts: list[Planting] = [here <-:Of:<-];
        if self.bed {
            starts = [p for p in starts if bed_of(p).name == self.bed];
        }
        for p in starts {
            self.seen.add(jid(p));
        }
        visit starts;
    }

    can spread with Planting entry {
        neighbours = plantings_in(bed_of(here));
        giver = plant_of(here).name;
        onward: list[Planting] = [];
        for helped in [here ->:Of:-> ->:Helps:->] {
            for q in [helped <-:Of:<-] {
                if q in neighbours and jid(q) not in self.seen {
                    self.seen.add(jid(q));
                    self.found.append(Affect(planting=q, helped_by=giver));
                    onward.append(q);
                }
            }
        }
        visit onward;
    }
}

def needs_water(on: str = "") -> list[Planting] {
    day = check_date(on) if on else today_iso();
    return [p for p in all_plantings() if water_due(p) <= day];
}

def ready_to_harvest(on: str = "") -> list[Planting] {
    day = check_date(on) if on else today_iso();
    return [p for p in all_plantings() if harvest_on(p) <= day];
}

def what_fits(bed_name: str) -> BedAdvice {
    b = find_bed(bed_name);
    advice = BedAdvice(bed=b.name, room=room_left(b));
    present = plants_in(b);
    for plant in all_plants() {
        notes = harm_notes(b, plant);
        if notes {
            advice.blocked.append(f"{plant.name} ({'; '.join(notes)})");
            continue;
        }
        fit = Fit(plant=plant.name);
        for other in present {
            if other != plant and helps(other, plant) {
                fit.helped_by.append(other.name);
            }
            if other != plant and helps(plant, other) {
                fit.helps.append(other.name);
            }
        }
        advice.fits.append(fit);
    }
    advice.fits = sorted(
        advice.fits,
        key=lambda (f: Fit) -> int { -(len(f.helped_by) + len(f.helps)) }
    );
    return advice;
}

def affected_by(plant_name: str, bed_name: str = "") -> list[Affect] {
    plant = find_plant(plant_name);
    only = "";
    if bed_name {
        only = find_bed(bed_name).name;
    }
    mine = [p for p in all_plantings() if plant_of(p) == plant and (not only or bed_of(p).name == only)];
    if not mine {
        where = f" in {only}" if only else "";
        raise NotFound(f"there is no {plant.name} planted{where}");
    }
    w = plant spawn Affected(bed=only);
    return w.found;
}

def describe_water(p: Planting, day: str) -> str {
    due = water_due(p);
    late = " (overdue since " + due + ")" if due < day else "";
    return f"{bed_of(p).name}: {p.count} {plant_of(p).name}, last watered {p.watered}{late}";
}

def describe_harvest(p: Planting) -> str {
    return f"{bed_of(p).name}: {p.count} {plant_of(p).name}, planted {p.planted}, ready since {harvest_on(p)}";
}

def describe_fit(f: Fit) -> str {
    why: list[str] = [];
    if f.helped_by {
        why.append("helped by " + ", ".join(f.helped_by));
    }
    if f.helps {
        why.append("helps " + ", ".join(f.helps));
    }
    return f.plant + (" (" + "; ".join(why) + ")" if why else "");
}

def describe_advice(a: BedAdvice) -> list[str] {
    lines: list[str] = [];
    if a.room <= 0 {
        lines.append(f"{a.bed} is full: nothing more fits until something comes out.");
        return lines;
    }
    lines.append(f"{a.bed} has room for {a.room} more. These go well there:");
    for f in a.fits {
        lines.append("  " + describe_fit(f));
    }
    if a.blocked {
        lines.append("Not these, because of a harm:");
        for b in a.blocked {
            lines.append("  " + b);
        }
    }
    return lines;
}

def describe_affect(a: Affect) -> str {
    p = a.planting;
    return f"{p.count} {plant_of(p).name} in {bed_of(p).name} (helped by {a.helped_by})";
}
