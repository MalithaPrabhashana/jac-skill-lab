impl show_beds(beds: list[BedView]) -> str {
    if not beds {
        return "no beds yet: add one with `plotkeeper add-bed NAME ROOM`";
    }
    lines: list[str] = [];
    for b in beds {
        lines.append(f"{b.name}: {b.used} of {b.room} planted");
        for v in b.plantings {
            lines.append(f"  {v.count} {v.plant}, planted {v.planted}, watered {v.watered}");
        }
    }
    return "\n".join(lines);
}

impl show_plants(plants: list[PlantView]) -> str {
    return "\n".join([
        f"{p.name}: water every {p.water_days} days, harvest after {p.harvest_days} days"
        for p in plants
    ]);
}

impl show_pairs(pairs: list[PairView]) -> str {
    helps = [f"  {v.first} helps {v.second}" for v in pairs if v.relation == "helps"];
    harms = [f"  {v.first} harms {v.second}" for v in pairs if v.relation == "harms"];
    return "\n".join(["helps:"] + sorted(helps) + ["harms:"] + sorted(harms));
}

impl show_water(due: list[WaterDue]) -> str {
    if not due {
        return "nothing needs water today";
    }
    return "\n".join([
        f"{d.count} {d.plant} in {d.bed}: last watered {d.last_watered}"
            + (
                f", {d.days_late} day{'s' if d.days_late > 1 else ''} late"
                    if d.days_late > 0
                    else ", due today"
            )
        for d in due
    ]);
}

impl show_harvest(ready: list[HarvestDue]) -> str {
    if not ready {
        return "nothing is ready to harvest";
    }
    return "\n".join([
        f"{h.count} {h.plant} in {h.bed}: planted {h.planted}, ready since {h.ready_on}"
        for h in ready
    ]);
}

impl show_fit(fit: BedFit) -> str {
    lines = [f"{fit.bed} has room for {fit.room_left} more"];
    lines.append("good companions: " + (", ".join(fit.good) or "none"));
    lines.append("no effect either way: " + (", ".join(fit.neutral) or "none"));
    lines.append("would clash: " + (", ".join(fit.bad) or "none"));
    return "\n".join(lines);
}

impl show_affected(plant_name: str, hit: list[PlantingView]) -> str {
    if not hit {
        return f"removing {plant_name} affects nothing else";
    }
    return "\n".join(
        [f"removing {plant_name} affects:"] + [f"  {v.count} {v.plant} in {v.bed}" for v in hit]
    );
}
