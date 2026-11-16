import from jaclang.byllm.lib { MockLLM }

obj House {
    has lights: dict[str, bool] = {};
    has target: float = 20.0;
}

glob house: House = House();

glob llm = MockLLM(outputs=["Turned the kitchen lights on."]);

def set_light(room: str, on: bool) -> str {
    house.lights[room] = on;
    state = "on" if on else "off";
    return f"Turned the {room} lights {state}.";
}
sem set_light = "Switch the lights in one room on or off.";
sem set_light.room = "Room name in lower case, for example kitchen.";

def set_temperature(celsius: float) -> str {
    if celsius < 10.0 or celsius > 30.0 {
        return f"Refused to set target to {celsius}C: out of the 10-30C range.";
    }
    house.target = celsius;
    return f"Heating target set to {celsius}C.";
}
sem set_temperature = "Set the heating target in degrees Celsius.";

def lights_on -> list[str] {
    rooms = [];
    for room in house.lights {
        if house.lights[room] {
            rooms.append(room);
        }
    }
    return sorted(rooms);
}
sem lights_on = "List the rooms whose lights are on.";

def command(text: str) -> str by llm(tools=[set_light, set_temperature, lights_on]);
sem command = "Carry out the user's smart-home voice command by calling the available tools as needed, then reply with a short confirmation.";
sem command.text = "The user's spoken command.";

with entry {
    print(command("Turn on the kitchen lights."));
    print(lights_on());
    print(house.target);
}
