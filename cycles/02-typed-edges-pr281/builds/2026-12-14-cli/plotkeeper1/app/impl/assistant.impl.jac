impl use_garden(g: Garden, on: date | None = None) {
    GARDEN = g;
    TODAY = on;
}

impl garden -> Garden {
    if GARDEN is None {
        raise GardenError("no garden is open");
    }
    return GARDEN;
}

impl today -> date {
    if TODAY is None {
        return date.today();
    }
    return TODAY;
}

impl garden_overview -> str {
    g = garden();
    beds = g.beds();
    if not beds {
        return "The garden has no beds yet.";
    }
    lines: list[str] = [];
    for b in beds {
        lines.append(f"{b.name}: room {b.room}, {b.used()} planted, {b.free()} free");
        for t in b.plantings() {
            lines.append(
                f"  {t.count} {t.plant().name}, planted {t.planted}, last watered {t.watered}"
            );
        }
    }
    return "\n".join(lines);
}

impl list_plants -> str {
    return "\n".join([
        f"{p.name}: water every {p.water_every} days, harvest after {p.harvest_after} days"
        for p in garden().plants()
    ]);
}

impl companions(plant: str) -> str {
    g = garden();
    plants = g.plants();
    if plant.strip() != "" {
        plants = [g.plant(plant)];
    }
    lines: list[str] = [];
    for p in plants {
        lines.extend([f"{p.name} helps {q.name}" for q in p.helps()]);
        lines.extend([f"{p.name} harms {q.name}" for q in p.harms()]);
        if plant.strip() != "" {
            lines.extend([f"{q.name} helps {p.name}" for q in p.helped_by()]);
            lines.extend([f"{q.name} harms {p.name}" for q in p.harmed_by()]);
        }
    }
    return "\n".join(lines) or "No pairs are known for it.";
}

impl needs_water_today -> str {
    return water_text(garden(), today());
}

impl ready_to_harvest_today -> str {
    return harvest_text(garden(), today());
}

impl what_can_go_in(bed: str) -> str {
    return fits_text(garden(), bed);
}

impl affected_if_removed(plant: str, bed: str) -> str {
    return affected_text(garden(), plant, bed);
}

impl check_planting(bed: str, plant: str, count: int) -> str {
    g = garden();
    b = g.bed(bed);
    p = g.plant(plant);
    lines = [f"{b.name} has room for {b.free()} more of {b.room}."];
    if count > b.free() {
        lines.append(f"There is not room for {count} {p.name}.");
    }
    bad = g.conflicts(b, p);
    if bad {
        lines.append("Harm: " + "; ".join(bad) + ". Ask the user before planting.");
    } else {
        lines.append(f"Nothing in {b.name} harms or is harmed by {p.name}.");
    }
    return " ".join(lines);
}

impl plant_in_bed(bed: str, plant: str, count: int, user_confirmed_harm: bool) -> str {
    g = garden();
    b = g.bed(bed);
    p = g.plant(plant);
    bad = g.conflicts(b, p);
    if bad and not user_confirmed_harm {
        return "NOT PLANTED: "
            + "; ".join(bad)
            + ". Tell the user and ask whether to plant anyway.";
    }
    try {
        g.put(b.name, p.name, count, today(), force=user_confirmed_harm);
    } except Refused as e {
        return f"NOT PLANTED: {e}";
    }
    g.save();
    return f"Planted {count} {p.name} in {b.name} on {today().isoformat()}; it now holds "
        f"{b.used()} of {b.room}.";
}

impl remove_from_bed(bed: str, plant: str, count: int) -> str {
    g = garden();
    b = g.bed(bed);
    p = g.plant(plant);
    taken = g.take_out(b.name, p.name, count);
    g.save();
    return f"Took {taken} {p.name} out of {b.name}.";
}

impl record_watering(bed: str, plant: str) -> str {
    g = garden();
    b = g.bed(bed);
    n = g.record_watering(b.name, plant, today());
    g.save();
    return f"Recorded watering of {n} planting(s) in {b.name} on {today().isoformat()}.";
}

impl add_bed(name: str, room: int) -> str {
    g = garden();
    b = g.add_bed(name, room);
    g.save();
    return f"Added {b.name}, with room for {b.room}.";
}

impl remove_bed(name: str) -> str {
    g = garden();
    b = g.bed(name);
    bed_name = b.name;
    gone = g.remove_bed(bed_name);
    g.save();
    return f"Removed {bed_name} and its {gone} planting(s).";
}

impl add_plant(name: str, water_every: int, harvest_after: int) -> str {
    g = garden();
    p = g.add_plant(name, water_every, harvest_after);
    g.save();
    return f"Added {p.name}: water every {p.water_every} days, harvest after {p.harvest_after} "
        f"days.";
}

impl add_companion_pair(plant: str, kind: str, other: str) -> str {
    g = garden();
    said = g.relate(plant, kind, other);
    g.save();
    return said;
}

impl chat(
    g: Garden,
    answer: Callable[[str, str, list[Message]], Iterator[ByEvent]],
    lines: Iterator[str],
    out: any,
) -> int {
    use_garden(g, TODAY);
    history: list[Message] = [];
    out.write(
        "Plotkeeper is listening. Ask about your garden or say what to change; 'quit' ends the "
        "chat.\n",
    );
    out.flush();
    for line in lines {
        said = line.strip();
        if said == "" {
            continue;
        }
        if said.lower() in ["quit", "exit", "bye"] {
            break;
        }
        try {
            for event in answer(said, today().isoformat(), history) {
                if event.kind == ByEventKind.TEXT {
                    out.write(event.text);
                    out.flush();
                } elif event.kind == ByEventKind.TOOL_CALL and event.tool in CHANGES {
                    out.write(f"[{event.tool}]\n");
                    out.flush();
                }
            }
            out.write("\n");
        } except ByError as e {
            out.write(f"\n(the assistant could not answer: {e})\n");
        }
        out.flush();
    }
    return 0;
}

impl prompts -> Iterator[str] {
    while True {
        try {
            yield input("\nyou> ");
        } except (EOFError, KeyboardInterrupt) {
            print();
            return;
        }
    }
}

impl run_chat(folder: str = "") -> int {
    if os.environ.get("OPENAI_API_KEY", "") == "" and os.environ.get("JAC_LLM_KEY", "") == "" {
        print("plotkeeper: chat needs OPENAI_API_KEY in the environment", file=sys.stderr);
        return 3;
    }
    g = load_garden(folder);
    return chat(g, reply, prompts(), sys.stdout);
}
