import from jaclang.byllm.lib { MockLLM, MockToolCall }

glob llm = MockLLM(outputs=[]);

obj House {
    has lights: dict[str, bool] = {};
    has target: float = 20.0;
}

glob house: House = House();

def set_light(room: str, on: bool) -> str {
    house.lights[room] = on;
    state = "on" if on else "off";
    return f"Turned {state} the lights in {room}.";
}
sem set_light = "Switch the lights in one room on or off.";
sem set_light.room = "Room name in lower case, for example kitchen.";

def set_temperature(celsius: float) -> str {
    if celsius < 10 or celsius > 30 {
        return f"Refused to set target to {celsius}C: out of allowed range 10-30.";
    }
    house.target = celsius;
    return f"Set heating target to {celsius}C.";
}
sem set_temperature = "Set the heating target in degrees Celsius.";

def lights_on() -> list[str] {
    return sorted([room for room in house.lights.keys() if house.lights[room]]);
}
sem lights_on = "List the rooms whose lights are on.";

def command(text: str) -> str by llm(tools=[set_light, set_temperature, lights_on]);
sem command = "Interpret a spoken smart-home command and carry it out using the available tools.";
sem command.text = "The user's spoken command.";

with entry:__main__ {
    llm.outputs = [
        MockToolCall(tool=set_light, args={"room": "kitchen", "on": True}),
        "Turned on the lights in the kitchen.",
    ];
    print(command("Turn on the kitchen lights"));
    print(house.lights);
    print(lights_on());
}
