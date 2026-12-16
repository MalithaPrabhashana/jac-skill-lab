import from datetime { date }

def test_keeper -> Keeper {
    k = open_keeper("", date(2026, 6, 1));
    k.add_bed("bed 1", 10);
    return k;
}

test "the assistant's tools are the Keeper's actions, each described" {
    tools = tools_of(test_keeper());
    names = [t.name for t in tools];
    for wanted in [
        "list_beds",
        "plant",
        "needs_water",
        "ready_to_harvest",
        "what_fits",
        "affected",
        "record_watering",
    ] {
        assert wanted in names, wanted;
    }
    assert len(set(names)) == len(names);
    for t in tools {
        assert t.doc, t.name;
    }
    plant_tool = [t for t in tools if t.name == "plant"][0];
    assert "confirmed" in plant_tool.schema["properties"];
}

test "a tool reads and changes the same garden as the commands" {
    k = test_keeper();
    tools = {t.name: t for t in tools_of(k)};
    tools["plant"].call({
        "plant": "tomato",
        "bed": "bed 1",
        "count": 3,
        "planted": "",
        "confirmed": False,
    });
    assert k.list_plantings("") == "#1 3 tomatoes in bed 1, planted 2026-06-01";
    assert "3 tomatoes" in str(tools["list_beds"].call({}).value);
}

test "the plant tool will not plant next to a harmful neighbour unless confirmed" {
    k = test_keeper();
    tools = {t.name: t for t in tools_of(k)};
    k.plant("tomato", "bed 1", 1, "", False);
    refused = False;
    try {
        tools["plant"].call({
            "plant": "potato",
            "bed": "bed 1",
            "count": 1,
            "planted": "",
            "confirmed": False,
        });
    } except Exception as e {
        refused = "harm" in str(e);
    }
    assert refused;
    assert len(k.garden.plantings()) == 1;
    tools["plant"].call({
        "plant": "potato",
        "bed": "bed 1",
        "count": 1,
        "planted": "",
        "confirmed": True,
    });
    assert len(k.garden.plantings()) == 2;
}

test "chat without a key says so and stops, asking no model" {
    os.environ["OPENAI_API_KEY"] = "";
    assert chat("", date(2026, 6, 1)) == 3;
}
