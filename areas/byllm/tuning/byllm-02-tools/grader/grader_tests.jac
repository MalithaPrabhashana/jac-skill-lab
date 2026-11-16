import main;
import from jaclang.byllm.lib { MockLLM, MockToolCall }
import from main { km_to_miles, kg_to_pounds, c_to_f, ask, ask_all }

def mock(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    main.llm = m;
    return m;
}

test "conversions are right" {
    assert abs(km_to_miles(10.0) - 6.21371) < 0.001;
    assert abs(kg_to_pounds(70.0) - 154.3234) < 0.001;
    assert abs(c_to_f(100.0) - 212.0) < 0.001;
    assert abs(c_to_f(-40.0) - (-40.0)) < 0.001;
}

test "ask answers with the model's reply" {
    mock(["About 6.2 miles."]);
    assert ask("10 km in miles?") == "About 6.2 miles.";
}

test "all three tools are offered by name" {
    m = mock(["ok"]);
    ask("hi");
    offered = str(m.sent("tools"));
    assert "km_to_miles" in offered and "kg_to_pounds" in offered and "c_to_f" in offered;
}

test "tools are described to the model" {
    m = mock(["ok"]);
    ask("hi");
    offered = str(m.sent("tools")).lower();
    assert "pound" in offered and "fahrenheit" in offered and "mile" in offered;
}

test "a tool call runs the real function and the answer comes back" {
    m = mock([MockToolCall(tool=kg_to_pounds, args={"kg": 70.0}), "70 kg is about 154.3 pounds."]);
    assert ask("How many pounds is 70 kg?") == "70 kg is about 154.3 pounds.";
    assert "154.32" in str(m.seen[-1]);
}

test "ask_all keeps order" {
    mock(["one", "two", "three"]);
    assert ask_all(["a", "b", "c"]) == ["one", "two", "three"];
}
