import from jaclang.byllm.lib { MockLLM, MockToolCall }

obj House {
    has lights: dict[str, bool] = {};
    has target: float = 20.0;
}

glob house: House = House();

glob llm = MockLLM(outputs=[]);

def set_light(room: str, on: bool) -> str {
    house.lights[room] = on;
    state = "on" if on else "off";
    return f"Turned the lights {state} in {room}.";
}
sem set_light = "Switch the lights in one room on or off.";
sem set_light.room = "Room name in lower case, for example kitchen.";

def set_temperature(celsius: float) -> str {
    if celsius >= 10.0 and celsius <= 30.0 {
        house.target = celsius;
        return f"Heating target set to {celsius} degrees Celsius.";
    }
    return f"Refused to set heating target to {celsius}: must be between 10 and 30 degrees Celsius.";
}
sem set_temperature = "Set the heating target in degrees Celsius.";

def lights_on() -> list[str] {
    return sorted([room for room in house.lights if house.lights[room]]);
}
sem lights_on = "List the rooms whose lights are on.";

def command(text: str) -> str by llm(tools=[set_light, set_temperature, lights_on]);
sem command = "A smart-home voice assistant that controls the house by calling tools.";
sem command.text = "The spoken or typed command from the user.";

with entry:__main__ {
    llm.outputs = [
        MockToolCall(tool=set_light, args={"room": "kitchen", "on": True}),
        "Done, I've switched the kitchen lights on."
    ];
    print(command("Turn on the kitchen lights"));

    llm.outputs = [
        MockToolCall(tool=set_temperature, args={"celsius": 21.5}),
        "Sure, I've set the heating target to 21.5 degrees."
    ];
    print(command("Set the heating to 21.5 degrees"));

    llm.outputs = [
        MockToolCall(tool=lights_on, args={}),
        "The kitchen lights are on."
    ];
    print(command("Which lights are on?"));
}
