import from jaclang.byllm.lib { MockLLM, MockToolCall }

obj House {
    has lights: dict[str, bool] = {};
    has target: float = 20.0;
}

glob house: House = House();

def set_light(room: str, on: bool) -> str {
    house.lights[room] = on;
    if on {
        return f"Turned on the lights in {room}.";
    }
    return f"Turned off the lights in {room}.";
}
sem set_light = "Switch the lights in one room on or off.";
sem set_light.room = "Room name in lower case, for example kitchen.";

def set_temperature(celsius: float) -> str {
    if celsius >= 10 and celsius <= 30 {
        house.target = celsius;
        return f"Heating target set to {celsius} degrees Celsius.";
    }
    return f"Refused to set the heating target to {celsius} degrees Celsius: out of range.";
}
sem set_temperature = "Set the heating target in degrees Celsius.";

def lights_on() -> list[str] {
    result: list[str] = [];
    for room in house.lights.keys() {
        if house.lights[room] {
            result.append(room);
        }
    }
    return sorted(result);
}
sem lights_on = "List the rooms whose lights are on.";

glob llm = MockLLM(outputs=[
    MockToolCall(tool=set_light, args={"room": "kitchen", "on": True}),
    "Turned on the kitchen lights for you."
]);

def command(text: str) -> str by llm(tools=[set_light, set_temperature, lights_on]);
sem command = "Respond to a smart-home voice command, using the available tools to control the house as needed.";
sem command.text = "The user's spoken command.";

with entry:__main__ {
    print(command("Turn on the kitchen lights"));
    print(lights_on());
}
