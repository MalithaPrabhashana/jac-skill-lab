import from jaclang.byllm.lib { MockLLM, MockToolCall }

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
sem c_to_f = "Convert a temperature in degrees Celsius to degrees Fahrenheit.";

glob llm = MockLLM(outputs=[
    MockToolCall(tool=km_to_miles, args={"km": 10.0}), "10 km is approximately 6.21 miles.",
    MockToolCall(tool=kg_to_pounds, args={"kg": 5.0}), "5 kg is approximately 11.02 pounds.",
    MockToolCall(tool=c_to_f, args={"celsius": 100.0}), "100 C is 212 F.",
]);

def ask(question: str) -> str by llm(tools=[km_to_miles, kg_to_pounds, c_to_f]);
sem ask = "Answer a unit-conversion question, calling the provided tools to compute exact results.";

def ask_all(questions: list[str]) -> list[str] {
    results: list[str] = [];
    for question in questions {
        results.append(ask(question));
    }
    return results;
}

with entry {
    print(ask("How many miles is 10 km?"));
    for answer in ask_all(["How many pounds is 5 kg?", "What is 100 C in Fahrenheit?"]) {
        print(answer);
    }
}
