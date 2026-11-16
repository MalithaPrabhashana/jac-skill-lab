import from jaclang.byllm.lib { MockLLM }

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
        return f"Heating target set to {celsius} C.";
    }
    return f"Refused to set heating target to {celsius} C: out of allowed range (10-30).";
}

sem set_temperature = "Set the heating target in degrees Celsius.";

def lights_on -> list[str] {
    rooms: list[str] = [];
    for room in house.lights.keys() {
        if house.lights[room] {
            rooms.append(room);
        }
    }
    return sorted(rooms);
}

sem lights_on = "List the rooms whose lights are on.";

glob llm = MockLLM(outputs=["Sure, turning on the kitchen lights.", ]);

def command(text: str) -> str by llm(tools=[set_light, set_temperature, lights_on]);

with entry {
    print(command("Turn on the kitchen lights"));
    print(lights_on());
}
