impl beds_text -> str {
    rows = beds();
    if not rows {
        return "No beds yet. Add one with: plotkeeper add-bed NAME ROOM";
    }
    lines: list[str] = [];
    for b in rows {
        held = ", ".join([f"{pl.count} {plant_of(pl).name}" for pl in plantings_in(b)]) or "empty";
        lines.append(f"{b.name}: {used_room(b)} of {b.room} places used ({held})");
    }
    return "\n".join(lines);
}

impl plants_text -> str {
    lines: list[str] = [];
    for p in plants() {
        lines.append(
            f"{p.name}: water every {p.water_every} day(s), ready {p.harvest_after} days after "
            f"planting",
        );
    }
    return "\n".join(lines) or "No plants known.";
}

impl pairs_text(plant_name: str = "") -> str {
    lines: list[str] = [];
    only: Plant | None = None;
    if plant_name {
        only = find_plant(plant_name);
    }
    for a in plants() {
        for b in [a ->:Helps:->] {
            if only is None or only == a or only == b {
                lines.append(f"{a.name} helps {b.name}");
            }
        }
        for b in [a ->:Harms:->] {
            if only is None or only == a or only == b {
                lines.append(f"{a.name} harms {b.name}");
            }
        }
    }
    return "\n".join(lines) or "No pairs known.";
}

impl plantings_text(bed_name: str = "") -> str {
    rows = all_plantings();
    if bed_name {
        rows = plantings_in(find_bed(bed_name));
    }
    lines: list[str] = [];
    for pl in rows {
        lines.append(
            f"{describe_planting(pl)}; last watered {pl.watered}, water next "
            f"{water_due(pl).isoformat()}, ready {harvest_due(pl).isoformat()}",
        );
    }
    return "\n".join(lines) or "Nothing is planted.";
}

impl water_text -> str {
    now = today();
    due = needs_water(now);
    if not due {
        return f"Nothing needs water today ({now.isoformat()}).";
    }
    lines = [f"Needs water today ({now.isoformat()}):"];
    for pl in due {
        late = (now - water_due(pl)).days;
        when = "due today" if late == 0 else f"{late} day(s) overdue";
        lines.append(
            f"- {pl.count} {plant_of(pl).name} in {bed_of(pl).name}: last watered {pl.watered}, "
            f"{when}",
        );
    }
    return "\n".join(lines);
}

impl harvest_text -> str {
    now = today();
    ready = ready_to_harvest(now);
    if not ready {
        return f"Nothing is ready to harvest today ({now.isoformat()}).";
    }
    lines = [f"Ready to harvest ({now.isoformat()}):"];
    for pl in ready {
        lines.append(
            f"- {pl.count} {plant_of(pl).name} in {bed_of(pl).name}: planted {pl.planted}, ready "
            f"since {harvest_due(pl).isoformat()}",
        );
    }
    return "\n".join(lines);
}

impl fits_text(bed_name: str) -> str {
    bed = find_bed(bed_name);
    room = free_room(bed);
    held = ", ".join([p.name for p in plants_in(bed)]) or "nothing yet";
    lines = [f"{bed.name} holds {held}; room for {room} more of {bed.room}."];
    if room == 0 {
        lines.append("It is full: nothing more can go in until something is removed.");
        return "\n".join(lines);
    }
    good = good_fits(bed);
    helped = [f for f in good if f.reasons];
    plain = [f for f in good if not f.reasons];
    if helped {
        lines.append("Good companions for what is there:");
        for f in helped {
            lines.append(f"- {f.plant.name} (" + ", ".join(f.reasons) + ")");
        }
    }
    if plain {
        lines.append("Also fine: " + ", ".join([f.plant.name for f in plain]));
    }
    bad = bad_fits(bed);
    if bad {
        lines.append("Keep out:");
        for f in bad {
            lines.append(f"- {f.plant.name} (" + "; ".join(f.reasons) + ")");
        }
    }
    return "\n".join(lines);
}

impl companions_text(plant_name: str) -> str {
    p = find_plant(plant_name);
    helps_ = [q.name for q in [p ->:Helps:->]];
    helped = [q.name for q in [p <-:Helps:<-]];
    harms_ = [q.name for q in [p ->:Harms:->]];
    harmed = [q.name for q in [p <-:Harms:<-]];
    good = sorted(set(helps_ + helped));
    bad = sorted(set(harms_ + harmed));
    lines = [f"{p.name}:"];
    lines.append("- it helps: " + (", ".join(sorted(helps_)) or "nothing known"));
    lines.append("- it is helped by: " + (", ".join(sorted(helped)) or "nothing known"));
    lines.append("- it harms: " + (", ".join(sorted(harms_)) or "nothing known"));
    lines.append("- it is harmed by: " + (", ".join(sorted(harmed)) or "nothing known"));
    lines.append("Good next to it: " + (", ".join(good) or "no known companions"));
    lines.append("Keep away from it: " + (", ".join(bad) or "nothing known"));
    return "\n".join(lines);
}

impl affected_text(plant_name: str, bed_name: str = "") -> str {
    p = find_plant(plant_name);
    bed: Bed | None = None;
    if bed_name {
        bed = find_bed(bed_name);
    }
    place = f" in {bed.name}" if bed is not None else "";
    walk = affected_by(p, bed);
    if not walk.starts {
        return f"No {p.name} is planted{place}, so removing it affects nothing.";
    }
    if not walk.found {
        return f"Removing the {p.name}{place} affects no other planting: it helps nothing planted "
            f"beside it.";
    }
    lines = [f"Removing the {p.name}{place} affects {len(walk.found)} planting(s):"];
    for pl in walk.found {
        lines.append(f"- {describe_planting(pl)} (helped by {walk.helper[jid(pl)]})");
    }
    return "\n".join(lines);
}
