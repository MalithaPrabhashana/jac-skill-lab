"""Questions about the garden: what needs water, what is ready, what fits a bed, and what a removal affects."""

import from datetime { date }

obj Fit {
    has name: str,
        helps: list[str] = [],
        helped_by: list[str] = [],
        trouble: list[str] = [];
}

obj Companions {
    has plant: str,
        good: list[str] = [],
        bad: list[str] = [],
        neutral: list[str] = [];
}

def days_between(earlier: str, later: date) -> int;

def last_watered(p: Planting) -> str;

def needs_water(today: date) -> list[Planting];

def ready_to_harvest(today: date) -> list[Planting];

def fits(bed: str) -> list[Fit];

def neighbours(plant: str) -> Companions;

walker Affected {
    has plant: str,
        bed: str = "",
        seen: set[str] = set(),
        found: list[Planting] = [];

    can start with Root entry;

    can at_bed with Bed entry;

    can at_planting with Planting entry;
}

def affected(plant: str, bed: str = "") -> list[Planting];

def water_text(today: date) -> str;

def harvest_text(today: date) -> str;

def fits_text(bed: str) -> str;

def neighbours_text(plant: str) -> str;

def affected_text(plant: str, bed: str = "") -> str;

def show_beds -> str;

def show_bed(called: str) -> str;

def show_plants -> str;

def show_pairs(only: str) -> str;

def show_plantings -> str;

def planting_labels(found: list[Planting]) -> list[str];

test "what needs water counts from the last watering, or from planting" {
    sample_garden();
    mark_watered("bed 1", "", "2026-12-14");
    due = planting_labels(needs_water(date(2026, 12, 15)));
    assert due == ["tomato@bed 2", "basil@bed 2"];
    assert planting_labels(needs_water(date(2026, 12, 14))) == ["tomato@bed 2"];
    mark_watered("bed 2", "", "2026-12-15");
    assert planting_labels(needs_water(date(2026, 12, 15))) == [];
}

test "what is ready to harvest" {
    sample_garden();
    assert planting_labels(ready_to_harvest(date(2026, 12, 15))) == [
        "squash@bed 1",
        "corn@bed 1",
        "beans@bed 1",
    ];
    assert planting_labels(ready_to_harvest(date(2026, 11, 25))) == ["squash@bed 1", "corn@bed 1"];
    assert planting_labels(ready_to_harvest(date(2026, 11, 24))) == [];
    assert planting_labels(ready_to_harvest(date(2026, 9, 2))) == [];
}

test "what can go in a bed keeps out what harms or is harmed by what is there" {
    sample_garden();
    found = fits("bed 2");
    bad = [f.name for f in found if f.trouble];
    assert sorted(bad) == ["fennel", "potato"];
    good = [f.name for f in found if not f.trouble];
    assert good[0] in ["basil", "marigold", "pepper", "tomato"];
    pepper = [f for f in found if f.name == "pepper"][0];
    assert pepper.helped_by == ["basil"];
    assert "room for 3 more" in fits_text("bed 2");
}

test "what can go next to a plant" {
    sample_garden();
    c = neighbours("basil");
    assert sorted(c.good) == ["pepper", "tomato"];
    assert c.bad == [];
    t = neighbours("tomatoes");
    assert sorted(t.bad) == ["fennel", "potato"];
    assert "basil" in t.good and "marigold" in t.good;
}

test "removing a plant affects what it helps, and what those help, each once" {
    sample_garden();
    assert planting_labels(affected("squash")) == ["corn@bed 1", "beans@bed 1"];
    assert planting_labels(affected("corn")) == ["beans@bed 1"];
    assert planting_labels(affected("beans")) == ["corn@bed 1"];
}

test "help only counts between plantings that share a bed" {
    sample_garden();
    assert planting_labels(affected("basil")) == ["tomato@bed 2"];
    assert planting_labels(affected("basil", "herbs")) == [];
    assert planting_labels(affected("basil", "bed 2")) == ["tomato@bed 2"];
    assert planting_labels(affected("tomato")) == [];
}

test "a long chain is followed however far it goes" {
    seed();
    for name in ["a", "b", "c", "d", "e"] {
        add_plant(name, 2, 30);
    }
    add_pair("a", "helps", "b");
    add_pair("b", "helps", "c");
    add_pair("c", "helps", "d");
    add_pair("d", "helps", "b");
    add_pair("a", "helps", "d");
    add_bed("long", 10);
    for name in ["a", "b", "c", "d", "e"] {
        plant_in("long", name, 1, "2026-12-01", False);
    }
    hit = planting_labels(affected("a"));
    assert sorted(hit) == ["b@long", "c@long", "d@long"];
    assert len(hit) == len(set(hit));
}

test "asking about a plant in a bed it is not in is a wrong name" {
    sample_garden();
    try {
        affected("basil", "bed 1");
        assert False, "no error";
    } except NotFound {}
}
