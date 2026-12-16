impl planting_line(pl: Planting) -> str {
    p = plant_of(pl);
    return f"#{pl.num}: {pl.count} {p.name} in {bed_of(pl).name}, planted {pl.planted}, last "
        f"watered {pl.watered}";
}

impl show_beds -> str {
    lines: list[str] = [];
    for b in beds() {
        held_here = plantings_in(b);
        held = ", ".join([f"{pl.count} {plant_of(pl).name} (#{pl.num})" for pl in held_here])
            or "empty";
        lines.append(f"{b.name}: room for {b.room}, {room_left(b)} free - {held}");
    }
    return "\n".join(lines) or "No beds yet. Add one with `plotkeeper add-bed NAME ROOM`.";
}

impl show_plants -> str {
    lines = [
        f"{p.name}: water every {p.water_every} day(s), ready {p.harvest_after} days after planting"
        for p in plants()
    ];
    return "\n".join(lines) or "No plants known.";
}

impl show_pairs(plant_name: str = "") -> str {
    only = "";
    if plant_name {
        only = find_plant(plant_name).name;
    }
    lines = [f"{a} {rel} {b}" for (a, rel, b) in pairs() if not only or only in (a, b)];
    return "\n".join(lines) or "No pairs listed.";
}

impl show_plantings(bed_name: str = "") -> str {
    chosen = plantings();
    if bed_name {
        chosen = plantings_in(find_bed(bed_name));
    }
    return "\n".join([planting_line(pl) for pl in chosen]) or "Nothing planted.";
}

impl show_water(on: date) -> str {
    lines: list[str] = [];
    for pl in needs_water(on) {
        due = next_water(pl);
        late = (on - due).days;
        when = "due today" if late == 0 else f"due since {due.isoformat()}, {late} day(s) late";
        lines.append(
            f"#{pl.num}: {pl.count} {plant_of(pl).name} in {bed_of(pl).name} - {when} (last "
            f"watered {pl.watered})",
        );
    }
    return "\n".join(lines) or f"Nothing needs water on {on.isoformat()}.";
}

impl show_harvest(on: date) -> str {
    lines: list[str] = [];
    for pl in ready_to_harvest(on) {
        ready = harvest_day(pl);
        lines.append(
            f"#{pl.num}: {pl.count} {plant_of(pl).name} in {bed_of(pl).name} - ready since "
            f"{ready.isoformat()}",
        );
    }
    return "\n".join(lines) or f"Nothing is ready to harvest on {on.isoformat()}.";
}

impl show_advice(bed_name: str) -> str {
    a = advise(bed_name);
    lines: list[str] = [];
    if a.room <= 0 {
        lines.append(f"{a.bed} is full: nothing more fits until something is taken out.");
    } else {
        lines.append(f"{a.bed} has room for {a.room} more.");
    }
    if a.good {
        lines.append("Good there (they help, or are helped by, what is planted):");
        lines.extend([f"  {f.plant} - with {', '.join(f.friends)}" for f in a.good]);
    }
    if a.fine {
        lines.append("Fine there: " + ", ".join([f.plant for f in a.fine]));
    }
    if a.bad {
        lines.append("Keep out (they harm, or are harmed by, what is planted):");
        lines.extend([f"  {f.plant} - against {', '.join(f.foes)}" for f in a.bad]);
    }
    return "\n".join(lines);
}

impl show_affected(name: str, bed_name: str = "") -> str {
    w = affected_by(name, bed_name);
    label = find_plant(name).name if not name.strip().lstrip("#").isdigit() else name;
    if name.strip().lstrip("#").isdigit() {
        pl = find_planting(int(name.strip().lstrip("#")));
        label = f"planting #{pl.num} ({pl.count} {plant_of(pl).name} in {bed_of(pl).name})";
    }
    if bed_name {
        label = f"{label} from {find_bed(bed_name).name}";
    }
    if not w.found {
        return f"Removing {label} affects no other planting: it helps nothing planted beside it.";
    }
    lines = [f"Removing {label} affects {len(w.found)} planting(s):"];
    for pl in w.found {
        lines.append(
            f"  #{pl.num}: {pl.count} {plant_of(pl).name} in {bed_of(pl).name} (helped by "
            f"{w.via[pl.num]})",
        );
    }
    return "\n".join(lines);
}
