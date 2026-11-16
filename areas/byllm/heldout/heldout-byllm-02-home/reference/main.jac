import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[]);

obj House {
    has lights: dict[str, bool] = {};
    has target: float = 20.0;
}

glob house: House = House();

def set_light(room: str, on: bool) -> str {
    house.lights[room] = on;
    return f"{room} lights {'on' if on else 'off'}";
}
sem set_light = "Switch the lights in one room on or off.";
sem set_light.room = "Room name in lower case, for example kitchen.";
sem set_light.on = "True to switch on, False to switch off.";

def set_temperature(celsius: float) -> str {
    if celsius < 10.0 or celsius > 30.0 {
        return f"Refused: {celsius} is outside 10 to 30 degrees.";
    }
    house.target = celsius;
    return f"Heating set to {celsius} degrees.";
}
sem set_temperature = "Set the heating target in degrees Celsius.";
sem set_temperature.celsius = "Target temperature in degrees Celsius.";

def lights_on() -> list[str] {
    return sorted([r for (r, on) in house.lights.items() if on]);
}
sem lights_on = "List the rooms whose lights are on.";

def command(text: str) -> str by llm(tools=[set_light, set_temperature, lights_on]);
sem command = "Carry out a spoken smart-home command, using the tools, and reply briefly.";
sem command.text = "What the user said.";

with entry:__main__ {
    print(set_light("kitchen", True), lights_on(), set_temperature(35.0));
}
