import from jaclang.byllm.lib { MockLLM, MockToolCall }

def km_to_miles(km: float) -> float {
    return km * 0.621371;
}

def kg_to_pounds(kg: float) -> float {
    return kg * 2.20462;
}

def c_to_f(celsius: float) -> float {
    return celsius * 9.0 / 5.0 + 32.0;
}

glob llm = MockLLM(outputs=[
    MockToolCall(tool=km_to_miles, args={"km": 10.0}),
    "10 kilometers is about 6.21 miles.",
    MockToolCall(tool=c_to_f, args={"celsius": 100.0}),
    "100 degrees Celsius is 212 degrees Fahrenheit."
]);

def ask(question: str) -> str by llm(tools=[km_to_miles, kg_to_pounds, c_to_f]);
sem ask = "Answers a unit-conversion question from the user, calling the provided tools to compute exact conversions instead of guessing.";
sem ask.question = "The user's unit-conversion question, in natural language.";

sem km_to_miles = "Converts a distance in kilometers to miles (1 km = 0.621371 miles).";
sem km_to_miles.km = "Distance in kilometers.";

sem kg_to_pounds = "Converts a mass in kilograms to pounds (1 kg = 2.20462 pounds).";
sem kg_to_pounds.kg = "Mass in kilograms.";

sem c_to_f = "Converts a temperature in degrees Celsius to degrees Fahrenheit.";
sem c_to_f.celsius = "Temperature in degrees Celsius.";

def ask_all(questions: list[str]) -> list[str] {
    answers: list[str] = [];
    for q in questions {
        answers.append(ask(q));
    }
    return answers;
}

with entry {
    results = ask_all([
        "How many miles is 10 km?",
        "What is 100 Celsius in Fahrenheit?"
    ]);
    for r in results {
        print(r);
    }
}
