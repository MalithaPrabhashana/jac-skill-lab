import io;
import os;

def empty_test_dir -> str {
    folder = os.environ["NEOJAC_TEST_DIR"];
    kept = os.path.join(folder, "plotkeeper.json");
    if os.path.exists(kept) {
        os.remove(kept);
    }
    return folder;
}

def fresh -> Garden {
    g = load_garden(empty_test_dir());
    g.add_bed("Bed 1", 6);
    g.add_bed("Bed 2", 4);
    use_garden(g, date(2026, 6, 10));
    return g;
}

def scripted(message: str, today_is: str, history: list[Message]) -> Iterator[ByEvent] {
    heard = len(history);
    history.append(Message(role="user", parts=[]));
    history.append(Message(role="assistant", parts=[]));
    if message == "plant" {
        yield ByEvent(kind=ByEventKind.TOOL_CALL, tool="plant_in_bed", args={}, call_id="1");
        yield ByEvent(
            kind=ByEventKind.TOOL_RESULT,
            tool="plant_in_bed",
            call_id="1",
            result=plant_in_bed("Bed 1", "tomato", 2, False),
        );
    }
    yield ByEvent(kind=ByEventKind.TEXT, text=f"heard {heard // 2} ");
    yield ByEvent(kind=ByEventKind.TEXT, text=f"before, on {today_is}");
    yield ByEvent(kind=ByEventKind.DONE, text="");
}

test "the tools plant, water and take out as asked" {
    g = fresh();
    assert "Planted 3 tomato in Bed 2" in plant_in_bed("bed 2", "tomatoes", 3, False);
    t = g.bed("Bed 2").plantings()[0];
    assert t.planted == "2026-06-10";
    assert "1 planting(s) in Bed 2" in record_watering("2", "");
    assert "Took 1 tomato out of Bed 2" in remove_from_bed("2", "tomato", 1);
    again = load_garden(os.environ["NEOJAC_TEST_DIR"]);
    assert again.bed("Bed 2").used() == 2;
}

test "planting next to a plant it harms needs the user's yes" {
    g = fresh();
    plant_in_bed("Bed 1", "tomato", 2, False);
    said = plant_in_bed("Bed 1", "fennel", 1, False);
    assert said.startswith("NOT PLANTED") and "fennel harms the tomato" in said;
    assert g.bed("Bed 1").used() == 2;
    assert "Harm" in check_planting("Bed 1", "fennel", 1);
    assert "Planted 1 fennel" in plant_in_bed("Bed 1", "fennel", 1, True);
    assert g.bed("Bed 1").used() == 3;
}

test "a bed with no room refuses and changes nothing" {
    g = fresh();
    said = plant_in_bed("Bed 2", "carrot", 5, False);
    assert said.startswith("NOT PLANTED") and "room for 4" in said;
    assert g.bed("Bed 2").used() == 0;
}

test "a wrong name raises, for the model to ask about" {
    fresh();
    try {
        plant_in_bed("bed 7", "tomato", 1, False);
        assert False, "no error";
    } except Exception as e {
        assert type(e).__name__ == "WrongName";
        assert "Bed 1, Bed 2" in str(e);
    }
}

test "the read tools answer the questions" {
    fresh();
    plant_in_bed("Bed 1", "basil", 1, False);
    plant_in_bed("Bed 1", "tomato", 2, False);
    assert "Bed 1: room 6, 3 planted, 3 free" in garden_overview();
    assert "basil helps tomato" in companions("tomato");
    assert "Nothing needs water" in needs_water_today();
    assert "Nothing is ready" in ready_to_harvest_today();
    assert "Keep out" in what_can_go_in("1");
    assert "2 tomato in Bed 1" in affected_if_removed("basil", "");
    assert "tomato" in list_plants();
}

test "the chat keeps the conversation, streams the answer and stops on quit" {
    g = fresh();
    out = io.StringIO();
    lines = ["hello", "", "plant", "again", "quit", "never read"];
    assert chat(g, scripted, iter(lines), out) == 0;
    text = out.getvalue();
    assert "heard 0 before, on 2026-06-10" in text;
    assert "[plant_in_bed]" in text;
    assert "heard 1 before" in text;
    assert "heard 2 before" in text;
    assert "heard 3" not in text;
    assert g.bed("Bed 1").used() == 2;
}

test "chat without a key says so" {
    os.environ["OPENAI_API_KEY"] = "";
    os.environ["JAC_LLM_KEY"] = "";
    assert run_chat(os.environ["NEOJAC_TEST_DIR"]) == 3;
}
