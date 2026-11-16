import from jaclang.byllm.lib { MockLLM, MockToolCall }

glob llm = MockLLM(outputs=[]);

def km_to_miles(km: float) -> float {
    return km * 0.621371;
}
sem km_to_miles = "Convert a distance in kilometers to miles.";

def kg_to_pounds(kg: float) -> float {
    return kg * 2.20462;
}
sem kg_to_pounds = "Convert a mass in kilograms to pounds.";

def c_to_f(celsius: float) -> float {
    return celsius * 9.0 / 5.0 + 32.0;
}
sem c_to_f = "Convert a temperature in Celsius to Fahrenheit.";

def ask(question: str) -> str by llm(tools=[km_to_miles, kg_to_pounds, c_to_f]);
sem ask = "Answer a unit-conversion question. Use the available tools to compute exact conversions instead of estimating.";

def ask_all(questions: list[str]) -> list[str] {
    results: list[str] = [];
    for q in questions {
        results.append(ask(q));
    }
    return results;
}

with entry:__main__ {
    llm.outputs = [
        MockToolCall(tool=km_to_miles, args={"km": 5.0}),
        "5 km is about 3.11 miles.",
        MockToolCall(tool=kg_to_pounds, args={"kg": 10.0}),
        "10 kg is about 22.05 pounds.",
        MockToolCall(tool=c_to_f, args={"celsius": 100.0}),
        "100°C is 212°F.",
    ];

    print(ask("How many miles is 5 km?"));
    print(ask("How many pounds is 10 kg?"));
    print(ask_all(["What is 100 Celsius in Fahrenheit?"]));
}
