impl to_data -> dict[str, any] {
    plant_rows: list[any] = [];
    help_rows: list[any] = [];
    harm_rows: list[any] = [];
    for p in plants() {
        plant_rows.append({
            "name": p.name,
            "water_every": p.water_every,
            "harvest_after": p.harvest_after,
        });
        for q in [p ->:Helps:->] {
            help_rows.append([p.name, q.name]);
        }
        for q in [p ->:Harms:->] {
            harm_rows.append([p.name, q.name]);
        }
    }
    bed_rows: list[any] = [];
    for b in beds() {
        rows: list[any] = [];
        for there in plantings_in(b) {
            rows.append({
                "plant": plant_of(there).name,
                "count": there.count,
                "planted": there.planted,
                "watered": there.watered,
            });
        }
        bed_rows.append({"name": b.name, "room": b.room, "plantings": rows});
    }
    return {"plants": plant_rows, "helps": help_rows, "harms": harm_rows, "beds": bed_rows};
}

impl from_data(data: any) {
    for row in data["plants"] {
        root ++> Plant(
            name=str(row["name"]),
            water_every=int(row["water_every"]),
            harvest_after=int(row["harvest_after"]),
        );
    }
    for pair in data["helps"] {
        find_plant(str(pair[0])) +>:Helps:+> find_plant(str(pair[1]));
    }
    for pair in data["harms"] {
        find_plant(str(pair[0])) +>:Harms:+> find_plant(str(pair[1]));
    }
    for row in data["beds"] {
        b = root ++> Bed(name=str(row["name"]), room=int(row["room"]));
        for item in row["plantings"] {
            there = b +>:Holds:+> Planting(
                count=int(item["count"]), planted=str(item["planted"]), watered=str(item["watered"])
            );
            there +>:Of:+> find_plant(str(item["plant"]));
        }
    }
}

impl load(path: str) {
    clear_garden();
    if not os.path.exists(path) {
        seed_builtins();
        return;
    }
    try {
        with open(path) as f {
            from_data(json.load(f));
        }
    } except (ValueError, KeyError, TypeError, IndexError, WrongName) as e {
        raise BadFile(f"{path} could not be read: {e}");
    }
}

impl save(path: str) {
    fresh = path + ".tmp";
    with open(fresh, "w") as f {
        json.dump(to_data(), f, indent=2);
        f.write("\n");
    }
    os.replace(fresh, path);
}
