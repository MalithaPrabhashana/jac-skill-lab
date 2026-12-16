glob DAY: date = date(2026, 6, 1);

def planted(g: Garden, plant: str, bed: Bed, count: int = 1, days_ago: int = 0) -> Planting {
    return g.put(g.find_plant(plant), bed, count, DAY - timedelta(days=days_ago), True);
}

def starter -> Garden {
    g = Garden();
    for (name, water_every, harvest_after) in [
        ("tomato", 2, 70),
        ("basil", 2, 30),
        ("carrot", 3, 70),
        ("onion", 4, 100),
        ("lettuce", 2, 45),
        ("potato", 4, 90),
        ("marigold", 4, 50),
    ] {
        g.add_plant(name, water_every, harvest_after);
    }
    for (a, b) in [
        ("tomato", "basil"),
        ("tomato", "carrot"),
        ("tomato", "marigold"),
        ("carrot", "onion"),
        ("carrot", "lettuce"),
    ] {
        g.add_pair(a, b, Relation.HELPS);
    }
    g.add_pair("tomato", "potato", Relation.HARMS);
    return g;
}

test "water is due its days after the last watering, or the planting" {
    g = starter();
    bed = g.add_bed("bed 1", 20);
    fresh = planted(g, "tomato", bed, days_ago=1);
    due_today = planted(g, "basil", bed, days_ago=2);
    late = planted(g, "carrot", bed, days_ago=10);
    watered = planted(g, "onion", bed, days_ago=10);
    g.water(watered, DAY - timedelta(days=1));
    assert water_due(fresh) == DAY + timedelta(days=1);
    assert [p.id for p in needs_water(g, DAY)] == [due_today.id, late.id];
    g.water(late, DAY);
    assert [p.id for p in needs_water(g, DAY)] == [due_today.id];
    assert len(needs_water(g, DAY + timedelta(days=3))) == 4;
}

test "a planting is ready to harvest its days after planting" {
    g = starter();
    bed = g.add_bed("bed 1", 20);
    basil = planted(g, "basil", bed, days_ago=30);
    planted(g, "basil", bed, days_ago=29);
    planted(g, "tomato", bed, days_ago=69);
    assert harvest_due(basil) == DAY;
    assert [p.id for p in ready_to_harvest(g, DAY)] == [basil.id];
    assert len(ready_to_harvest(g, DAY + timedelta(days=1))) == 3;
}

test "what fits puts helpers first and harmful plants last" {
    g = starter();
    bed = g.add_bed("bed 1", 20);
    planted(g, "tomato", bed);
    fits = what_fits(g, bed);
    by_name = {f.plant.name: f for f in fits};
    assert by_name["basil"].friends == ["tomato"];
    assert by_name["potato"].foes == ["tomato"];
    assert by_name["onion"].friends == [] and by_name["onion"].foes == [];
    assert fits[-1].plant.name == "potato";
    assert fits[0].plant.name in ["basil", "carrot", "marigold"];
}

test "removing a plant affects what it helps, and what those help, each once" {
    g = starter();
    one = g.add_bed("bed 1", 20);
    two = g.add_bed("bed 2", 20);
    basil = planted(g, "basil", one);
    tomato = planted(g, "tomato", one);
    carrot = planted(g, "carrot", one);
    onion = planted(g, "onion", one);
    lettuce = planted(g, "lettuce", one);
    second_tomato = planted(g, "tomato", one);
    planted(g, "potato", one);
    planted(g, "carrot", two);
    walk = affected_by_removing(g, [basil]);
    ids = [p.id for p in walk.found];
    assert sorted(ids) == sorted([tomato.id, second_tomato.id, carrot.id, onion.id, lettuce.id]);
    assert len(ids) == len(set(ids));
    assert walk.helper[tomato.id] == "basil";
    assert walk.helper[onion.id] == "carrot";
}

test "a removal's effect stays in the beds the plant shares" {
    g = starter();
    one = g.add_bed("bed 1", 20);
    two = g.add_bed("bed 2", 20);
    basil = planted(g, "basil", one);
    planted(g, "tomato", two);
    planted(g, "onion", one);
    assert affected_by_removing(g, [basil]).found == [];
}

test "every planting of the removed plant is a start, and none is listed" {
    g = starter();
    one = g.add_bed("bed 1", 20);
    two = g.add_bed("bed 2", 20);
    tomatoes = [planted(g, "tomato", one), planted(g, "tomato", two), planted(g, "tomato", two)];
    basil_one = planted(g, "basil", one);
    basil_two = planted(g, "basil", two);
    found = affected_by_removing(g, tomatoes).found;
    assert sorted([p.id for p in found]) == [basil_one.id, basil_two.id];
}
