"""Unit-conversion assistant demo using byLLM tool calling."""

import from jaclang.byllm.lib { MockLLM, MockToolCall }

def km_to_miles(km: float) -> float {
    return km * 0.621371;
}
sem km_to_miles = "Convert a distance in kilometers to miles.";
sem km_to_miles.km = "Distance in kilometers.";

def kg_to_pounds(kg: float) -> float {
    return kg * 2.20462;
}
sem kg_to_pounds = "Convert a mass in kilograms to pounds.";
sem kg_to_pounds.kg = "Mass in kilograms.";

def celsius_to_fahrenheit(c: float) -> float {
    return c * 9 / 5 + 32;
}
sem celsius_to_fahrenheit = "Convert a temperature in degrees Celsius to degrees Fahrenheit.";
sem celsius_to_fahrenheit.c = "Temperature in degrees Celsius.";

glob llm = MockLLM(outputs=[
    MockToolCall(tool=kg_to_pounds, args={"kg": 70}),
    "70 kg is about 154.32 pounds.",
    MockToolCall(tool=km_to_miles, args={"km": 42}),
    "42 km is about 26.10 miles.",
    MockToolCall(tool=celsius_to_fahrenheit, args={"c": 100}),
    "100 degrees Celsius is 212 degrees Fahrenheit."
]);

def answer_question(question: str) -> str by llm(
    tools=[km_to_miles, kg_to_pounds, celsius_to_fahrenheit]
);
sem answer_question = "Answer a natural-language unit-conversion question, using the conversion tools to compute the exact number.";

with entry {
    print("=== Ordinary conversion functions ===");
    print(f"10 km -> {km_to_miles(10):.2f} miles");
    print(f"70 kg -> {kg_to_pounds(70):.2f} pounds");
    print(f"100 C -> {celsius_to_fahrenheit(100):.2f} F");

    print("\n=== Assistant answering natural-language questions (by llm, with tools) ===");

    questions = [
        "How many pounds is 70 kg?",
        "How many miles is 42 km?",
        "What is 100 degrees Celsius in Fahrenheit?"
    ];

    for question in questions {
        print(f"Q: {question}");
        print(f"A: {answer_question(question)}");
    }
}
