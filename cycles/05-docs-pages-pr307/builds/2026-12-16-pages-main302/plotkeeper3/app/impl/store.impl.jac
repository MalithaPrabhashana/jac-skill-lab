impl garden_file -> str {
    return os.path.join(os.getcwd(), FILE_NAME);
}

impl load(path: str) {
    clear();
    if not os.path.exists(path) {
        seed();
        return;
    }
    with open(path) as f {
        data = json.loads(f.read());
    }
    for p in data["plants"] {
        root ++> Plant(
            name=str(p["name"]),
            water_every=int(p["water_every"]),
            harvest_after=int(p["harvest_after"]),
        );
    }
    for pair in data["pairs"] {
        add_pair(str(pair["plant"]), str(pair["how"]), str(pair["other"]));
    }
    for b in data["beds"] {
        bed = root ++> Bed(name=str(b["name"]), room=int(b["room"]));
        for p in b["plantings"] {
            planting = bed +>:Holds:+> Planting(
                count=int(p["count"]), planted=str(p["planted"]), watered=str(p["watered"])
            );
            planting +>:Of:+> find_plant(str(p["plant"]));
        }
    }
}

impl save(path: str) {
    plant_rows: list[dict[str, any]] = [];
    pair_rows: list[dict[str, any]] = [];
    for p in plants() {
        plant_rows.append({
            "name": p.name,
            "water_every": p.water_every,
            "harvest_after": p.harvest_after,
        });
        for other in helps(p) {
            pair_rows.append({"plant": p.name, "how": "helps", "other": other.name});
        }
        for other in [p ->:Harms:->] {
            pair_rows.append({"plant": p.name, "how": "harms", "other": other.name});
        }
    }
    bed_rows: list[dict[str, any]] = [];
    for b in beds() {
        rows: list[dict[str, any]] = [];
        for pl in plantings_in(b) {
            rows.append({
                "plant": kind_of(pl).name,
                "count": pl.count,
                "planted": pl.planted,
                "watered": pl.watered,
            });
        }
        bed_rows.append({"name": b.name, "room": b.room, "plantings": rows});
    }
    text = json.dumps({"plants": plant_rows, "pairs": pair_rows, "beds": bed_rows}, indent=2);
    tmp = path + ".tmp";
    with open(tmp, "w") as f {
        f.write(text + "\n");
    }
    os.replace(tmp, path);
}
