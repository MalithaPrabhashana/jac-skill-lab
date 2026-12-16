impl garden_file -> str {
    named = os.environ.get("PLOTKEEPER_FILE", "");
    if named {
        return named;
    }
    return os.path.join(os.getcwd(), "plotkeeper.json");
}

impl garden_to_dict -> dict[str, any] {
    plants: list[dict[str, any]] = [];
    pairs: list[dict[str, any]] = [];
    for p in all_plants() {
        plants.append({
            "name": p.name,
            "water_every": p.water_every,
            "harvest_after": p.harvest_after,
        });
        for q in [p ->:Helps:->] {
            pairs.append({"plant": p.name, "kind": "helps", "other": q.name});
        }
        for q in [p ->:Harms:->] {
            pairs.append({"plant": p.name, "kind": "harms", "other": q.name});
        }
    }
    beds: list[dict[str, any]] = [];
    for b in all_beds() {
        rows: list[dict[str, any]] = [];
        for pt in plantings_in(b) {
            rows.append({
                "plant": plant_of(pt).name,
                "count": pt.count,
                "planted": pt.planted,
                "watered": pt.watered,
            });
        }
        beds.append({"name": b.name, "room": b.room, "plantings": rows});
    }
    return {"plotkeeper": 1, "plants": plants, "pairs": pairs, "beds": beds};
}

impl garden_from_dict(data: dict[str, any]) {
    clear_garden();
    for p in data["plants"] {
        new_plant(str(p["name"]), int(p["water_every"]), int(p["harvest_after"]));
    }
    for r in data["pairs"] {
        link(find_plant(str(r["plant"])), str(r["kind"]), find_plant(str(r["other"])));
    }
    for b in data["beds"] {
        bed = new_bed(str(b["name"]), int(b["room"]));
        for row in b["plantings"] {
            pt = Planting(
                count=int(row["count"]), planted=str(row["planted"]), watered=str(row["watered"])
            );
            bed +>:Holds:+> pt;
            pt +>:Of:+> find_plant(str(row["plant"]));
        }
    }
}

impl load_garden(path: str) {
    if not os.path.exists(path) {
        clear_garden();
        seed_builtin();
        return;
    }
    with open(path) as f {
        garden_from_dict(json.load(f));
    }
}

impl save_garden(path: str) {
    fresh = path + ".new";
    with open(fresh, "w") as f {
        json.dump(garden_to_dict(), f, indent=2);
        f.write("\n");
    }
    os.replace(fresh, path);
}
