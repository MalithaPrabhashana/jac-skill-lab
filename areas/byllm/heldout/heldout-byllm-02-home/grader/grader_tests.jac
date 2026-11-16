import main;
import from jaclang.byllm.lib { MockLLM, MockToolCall }
import from main { House, set_light, set_temperature, lights_on, command }

def mock(outs: list[any]) -> MockLLM {
    main.house = House();
    m = MockLLM(outputs=outs);
    main.llm = m;
    return m;
}

test "lights switch and list sorted" {
    mock([]);
    set_light("study", True); set_light("bath", True); set_light("hall", True); set_light("hall", False);
    assert lights_on() == ["bath", "study"];
    assert main.house.lights["hall"] == False;
}

test "temperature range is enforced, edges included" {
    mock([]);
    set_temperature(35.0);
    assert main.house.target == 20.0;
    set_temperature(9.5);
    assert main.house.target == 20.0;
    set_temperature(30.0);
    assert main.house.target == 30.0;
    set_temperature(10.0);
    assert main.house.target == 10.0;
}

test "command returns the model's reply" {
    m = mock(["All set."]);
    assert command("good night") == "All set.";
    assert "good night" in str(m.seen[0]);
}

test "all three tools are offered" {
    m = mock(["ok"]);
    command("hi");
    offered = str(m.sent("tools"));
    assert "set_light" in offered and "set_temperature" in offered and "lights_on" in offered;
}

test "tools and the room parameter are described" {
    m = mock(["ok"]);
    command("hi");
    offered = str(m.sent("tools"));
    assert "Switch the lights in one room on or off" in offered;
    assert "Room name in lower case, for example kitchen" in offered;
    assert "Set the heating target in degrees Celsius" in offered;
    assert "List the rooms whose lights are on" in offered;
}

test "a tool call changes the house" {
    m = mock([MockToolCall(tool=set_light, args={"room": "kitchen", "on": True}), "Kitchen lights are on."]);
    assert command("kitchen lights on") == "Kitchen lights are on.";
    assert main.house.lights == {"kitchen": True};
    assert m.exhausted();
}

test "tool results go back to the model" {
    m = mock([
        MockToolCall(tool=set_light, args={"room": "garage", "on": True}),
        MockToolCall(tool=lights_on, args={}),
        "The garage is lit."
    ]);
    assert command("light the garage and tell me what is on") == "The garage is lit.";
    assert "garage" in str(m.seen[-1]);
    assert len(m.seen) == 3;
}

test "a refused temperature through the model leaves the target" {
    mock([MockToolCall(tool=set_temperature, args={"celsius": 45.0}), "I cannot do that."]);
    assert command("make it 45 degrees") == "I cannot do that.";
    assert main.house.target == 20.0;
}
