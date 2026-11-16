import from jaclang.byllm.lib { MockLLM, MockToolCall }

obj House {
    has lights: dict[str, bool] = {},
        target: float = 20.0;
}

glob house: House = House();

def set_light(room: str, on: bool) -> str {
    house.lights[room] = on;
    return f"{room} lights turned {'on' if on else 'off'}.";
}

sem set_light = "Switch the lights in one room on or off.";
sem set_light.room = "Room name in lower case, for example kitchen.";

def set_temperature(celsius: float) -> str {
    if celsius < 10 or celsius > 30 {
        return f"Refused to set target to {celsius}C: out of allowed range 10-30.";
    }
    house.target = celsius;
    return f"Heating target set to {celsius}C.";
}

sem set_temperature = "Set the heating target in degrees Celsius.";

def lights_on() -> list[str] {
    on_rooms: list[str] = [];
    for (room, on) in house.lights.items() {
        if on {
            on_rooms.append(room);
        }
    }
    return sorted(on_rooms);
}

sem lights_on = "List the rooms whose lights are on.";

glob llm = MockLLM(outputs=[
    MockToolCall(tool=set_light, args={"room": "kitchen", "on": True}),
    "Turned the kitchen lights on."
]);

def command(text: str) -> str by llm(tools=[set_light, set_temperature, lights_on]);

with entry {
    print(command("Turn on the kitchen lights."));
    print(house.lights);
    house.lights.clear();
    house.target = 20.0;
}
