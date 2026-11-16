import from jaclang.byllm.lib { MockLLM, MockToolCall }

glob llm = MockLLM(outputs=[]);

obj House {
    has lights: dict[str, bool] = {};
    has target: float = 20.0;
}

glob house: House = House();

def set_light(room: str, on: bool) -> str {
    house.lights[room] = on;
    return f"{room} lights turned {'on' if on else 'off'}.";
}
sem set_light = "Switch the lights in one room on or off.";
sem set_light.room = "Room name in lower case, for example kitchen.";

def set_temperature(celsius: float) -> str {
    if celsius >= 10.0 and celsius <= 30.0 {
        house.target = celsius;
        return f"Heating target set to {celsius}C.";
    }
    return f"Refused: {celsius}C is outside the allowed range of 10 to 30C.";
}
sem set_temperature = "Set the heating target in degrees Celsius.";

def lights_on -> list[str] {
    return sorted([room for room in house.lights.keys() if house.lights[room]]);
}
sem lights_on = "List the rooms whose lights are on.";

def command(text: str) -> str by llm(tools=[set_light, set_temperature, lights_on]);
sem command = "Control a smart home assistant: interpret the user's spoken command, call the available tools as needed to carry it out, then reply with a short confirmation.";
sem command.text = "The user's spoken command.";

with entry:__main__ {
    llm.outputs = [
        MockToolCall(tool=set_light, args={"room": "kitchen", "on": True}),
        "Kitchen lights are now on.",
    ];
    print(command("Turn on the kitchen lights"));

    llm.outputs = [
        MockToolCall(tool=set_temperature, args={"celsius": 22.0}),
        "Heating target set to 22C.",
    ];
    print(command("Set the heating to 22 degrees"));

    llm.outputs = [
        MockToolCall(tool=lights_on, args={}),
        "The kitchen lights are on.",
    ];
    print(command("Which lights are on?"));
}
