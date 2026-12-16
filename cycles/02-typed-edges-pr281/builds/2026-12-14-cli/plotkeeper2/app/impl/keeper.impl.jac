impl open_keeper(path: str, today: date) -> Keeper {
    return Keeper(garden=load_garden(path), today=today, path=path);
}

impl describe(p: Planting) -> str {
    watered = p.watered;
    last = f", watered {watered.isoformat()}" if watered is not None else "";
    return f"#{p.id} {plural(p.count, p.kind().name)} in {p.bed().name}, planted "
        f"{p.planted.isoformat()}{last}";
}

impl plural(n: int, word: str) -> str {
    if n == 1 {
        return f"1 {word}";
    }
    if word.endswith("o") or word.endswith("sh") or word.endswith("ch") {
        return f"{n} {word}es";
    }
    return f"{n} {word}s";
}

impl Keeper.keep {
    if self.path {
        self.garden.save(self.path);
    }
}

impl Keeper.list_beds -> str {
    beds = self.garden.beds();
    if not beds {
        return "No beds yet.";
    }
    lines: list[str] = [];
    for b in beds {
        inside = [describe(p) for p in b.plantings()];
        lines.append(f"{b.name}: {self.garden.used(b)} of {b.size} places used");
        for line in inside {
            lines.append("  " + line);
        }
    }
    return "\n".join(lines);
}

impl Keeper.list_plants -> str {
    lines = [
        f"{p.name}: water every {plural(p.water_every, 'day')}, harvest after "
        f"{plural(p.harvest_after, 'day')}"
        for p in sorted(self.garden.plants(), key=lambda (p: Plant) -> str { p.name })
    ];
    return "\n".join(lines) if lines else "No plants yet.";
}

impl Keeper.list_pairs(plant: str) -> str {
    pairs = self.garden.pairs();
    if plant.strip() {
        name = self.garden.find_plant(plant).name;
        pairs = [p for p in pairs if p.first == name or p.second == name];
    }
    if not pairs {
        return "No pairs.";
    }
    return "\n".join([f"{p.first} {p.relation.value} {p.second}" for p in pairs]);
}

impl Keeper.list_plantings(bed: str) -> str {
    found = self.garden.plantings();
    if bed.strip() {
        b = self.garden.find_bed(bed);
        found = [p for p in found if p.bed() is b];
    }
    if not found {
        return "Nothing is planted.";
    }
    return "\n".join([describe(p) for p in found]);
}

impl Keeper.add_bed(name: str, size: int) -> str {
    b = self.garden.add_bed(name, size);
    self.keep();
    return f"Added {b.name}, with room for {plural(b.size, 'plant')}.";
}

impl Keeper.remove_bed(name: str) -> str {
    bed_name = self.garden.find_bed(name).name;
    gone = self.garden.remove_bed(name);
    self.keep();
    if not gone {
        return f"Removed {bed_name}.";
    }
    return f"Removed {bed_name} and its {plural(len(gone), 'planting')}.";
}

impl Keeper.add_plant(name: str, water_every: int, harvest_after: int) -> str {
    p = self.garden.add_plant(name, water_every, harvest_after);
    self.keep();
    return f"Added {p.name}: water every {plural(p.water_every, 'day')}, harvest after "
        f"{plural(p.harvest_after, 'day')}.";
}

impl Keeper.add_pair(first: str, second: str, relation: str) -> str {
    wanted = relation.strip().lower();
    if wanted not in ["helps", "harms"] {
        raise Refused(f"'{relation}' is not a relation; say 'helps' or 'harms'.");
    }
    pair = self.garden.add_pair(first, second, Relation(wanted));
    self.keep();
    return f"Noted: {pair.first} and {pair.second} "
        f"{'help' if pair.relation == Relation.HELPS else 'harm'} each other.";
}

impl Keeper.plant(plant: str, bed: str, count: int, planted: str, confirmed: bool) -> str {
    kind = self.garden.find_plant(plant);
    b = self.garden.find_bed(bed);
    day = parse_day(planted) if planted.strip() else self.today;
    clashing = self.garden.clashes(kind, b);
    p = self.garden.put(kind, b, count, day, confirmed);
    self.keep();
    said = f"Planted {describe(p)}.";
    if clashing {
        said += f" Note: it shares the bed with {', '.join([c.name for c in clashing])}, which it "
            f"harms.";
    }
    return said;
}

impl Keeper.remove_planting(id: int) -> str {
    p = self.garden.find_planting(id);
    said = f"Removed {describe(p)}.";
    self.garden.take_out(id);
    self.keep();
    return said;
}

impl Keeper.record_watering(ids: list[int], bed: str, all_due: bool) -> str {
    chosen: list[Planting] = [self.garden.find_planting(i) for i in ids];
    if bed.strip() {
        b = self.garden.find_bed(bed);
        chosen.extend(b.plantings());
    }
    if all_due {
        chosen.extend(needs_water(self.garden, self.today));
    }
    if not chosen {
        return "Nothing to water."
            if all_due
            else "Nothing to water: name plantings, a bed, or everything due.";
    }
    seen: set[int] = set();
    done: list[str] = [];
    for p in chosen {
        if p.id not in seen {
            seen.add(p.id);
            self.garden.water(p, self.today);
            done.append("  " + describe(p));
        }
    }
    self.keep();
    return "Watered:\n" + "\n".join(done);
}

impl Keeper.needs_water -> str {
    due = needs_water(self.garden, self.today);
    if not due {
        return f"Nothing needs water today ({self.today.isoformat()}).";
    }
    lines = [f"Needs water today ({self.today.isoformat()}):"];
    for p in due {
        late = (self.today - water_due(p)).days;
        when = "due today"
            if late == 0
            else f"due {water_due(p).isoformat()}, {plural(late, 'day')} late";
        lines.append(f"  {describe(p)} ({when})");
    }
    return "\n".join(lines);
}

impl Keeper.ready_to_harvest -> str {
    ready = ready_to_harvest(self.garden, self.today);
    if not ready {
        return f"Nothing is ready to harvest today ({self.today.isoformat()}).";
    }
    lines = [f"Ready to harvest today ({self.today.isoformat()}):"];
    for p in ready {
        lines.append(f"  {describe(p)} (ready since {harvest_due(p).isoformat()})");
    }
    return "\n".join(lines);
}

impl Keeper.what_fits(bed: str) -> str {
    b = self.garden.find_bed(bed);
    room = b.size - self.garden.used(b);
    there = sorted({p.kind().name for p in b.plantings()});
    holds = f"Already there: {', '.join(there)}." if there else "It is empty.";
    if room <= 0 {
        return f"{b.name} is full ({b.size} of {b.size} places used). {holds}";
    }
    fits = what_fits(self.garden, b);
    good = [
        f"{f.plant.name} (helps {', '.join(f.friends)})"
        for f in fits
        if f.friends and not f.foes
    ];
    plain = [f.plant.name for f in fits if not f.friends and not f.foes];
    mixed = [
        f"{f.plant.name} (helps {', '.join(f.friends)} but harms {', '.join(f.foes)})"
        for f in fits
        if f.friends and f.foes
    ];
    bad = [f"{f.plant.name} (harms {', '.join(f.foes)})" for f in fits if f.foes and not f.friends];
    lines = [f"{b.name} has room for {plural(room, 'more plant')}. {holds}"];
    if good {
        lines.append("Good neighbours: " + ", ".join(good) + ".");
    }
    if plain {
        lines.append("Fine, neither helps nor harms: " + ", ".join(plain) + ".");
    }
    if mixed {
        lines.append("Mixed: " + ", ".join(mixed) + ".");
    }
    if bad {
        lines.append("Keep out: " + ", ".join(bad) + ".");
    }
    return "\n".join(lines);
}

impl Keeper.affected(plant: str, bed: str) -> str {
    wanted = plant.strip().lstrip("#");
    starts: list[Planting] = [];
    what = "";
    if wanted.isdigit() {
        one = self.garden.find_planting(int(wanted));
        starts.append(one);
        what = f"planting #{one.id} ({one.kind().name} in {one.bed().name})";
    } else {
        kind = self.garden.find_plant(wanted);
        starts = [p for p in self.garden.plantings() if p.kind() is kind];
        what = kind.name;
    }
    if bed.strip() {
        b = self.garden.find_bed(bed);
        starts = [p for p in starts if p.bed() is b];
        what += f" from {b.name}";
    }
    if not starts {
        return f"No {what} is planted, so removing it affects nothing.";
    }
    walk = affected_by_removing(self.garden, starts);
    if not walk.found {
        return f"Removing {what} affects no other planting: it helps nothing planted beside it.";
    }
    found = sorted(walk.found, key=lambda (p: Planting) -> int { p.id });
    lines = [f"Removing {what} affects {plural(len(found), 'planting')}:"];
    for p in found {
        lines.append(f"  {describe(p)} (helped by {walk.helper[p.id]})");
    }
    return "\n".join(lines);
}
