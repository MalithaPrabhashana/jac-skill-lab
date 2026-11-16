import from jaclang.byllm.lib { MockLLM }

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
sem ask = "Answer a unit-conversion question. Use the provided tools to compute exact conversions instead of estimating.";
sem ask.question = "The user's question about converting between units.";

def ask_all(questions: list[str]) -> list[str] {
    result: list[str] = [];
    for q in questions {
        result.append(ask(q));
    }
    return result;
}

with entry:__main__ {
    llm.outputs = [
        "10 kilometers is approximately 6.21 miles.",
        "5 kilograms is approximately 11.02 pounds.",
        "100 degrees Celsius is 212 degrees Fahrenheit."
    ];
    print(ask_all([
        "How many miles is 10 km?",
        "How many pounds is 5 kg?",
        "What is 100 C in F?"
    ]));
}
