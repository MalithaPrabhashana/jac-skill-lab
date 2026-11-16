import from jaclang.byllm.lib { MockLLM, MockToolCall }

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
        return f"Refused to set temperature to {celsius}: outside the allowed range of 10 to 30 Celsius.";
    }
    house.target = celsius;
    return f"Set the heating target to {celsius} Celsius.";
}
sem set_temperature = "Set the heating target in degrees Celsius.";

def lights_on() -> list[str] {
    rooms: list[str] = [];
    for room in house.lights.keys() {
        if house.lights[room] {
            rooms.append(room);
        }
    }
    return sorted(rooms);
}
sem lights_on = "List the rooms whose lights are on.";

glob llm = MockLLM(outputs=[
    MockToolCall(tool=set_light, args={"room": "kitchen", "on": True}),
    "Turned on the kitchen lights for you."
]);

def command(text: str) -> str by llm(tools=[set_light, set_temperature, lights_on]);
sem command = "Control the smart home by calling the available tools based on the user's spoken command.";
sem command.text = "The user's voice command as plain text.";

with entry {
    print(command("Turn on the kitchen lights"));
    print(lights_on());
}
