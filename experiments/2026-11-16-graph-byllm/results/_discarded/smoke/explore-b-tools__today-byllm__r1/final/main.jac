import from jaclang.byllm.lib { MockLLM, MockToolCall }

def km_to_miles(km: float) -> float {
    return km * 0.621371;
}
sem km_to_miles = "Convert a distance from kilometers to miles.";
sem km_to_miles.km = "The distance in kilometers.";

def kg_to_pounds(kg: float) -> float {
    return kg * 2.20462;
}
sem kg_to_pounds = "Convert a mass from kilograms to pounds.";
sem kg_to_pounds.kg = "The mass in kilograms.";

def celsius_to_fahrenheit(celsius: float) -> float {
    return celsius * 9.0 / 5.0 + 32.0;
}
sem celsius_to_fahrenheit = "Convert a temperature from Celsius to Fahrenheit.";
sem celsius_to_fahrenheit.celsius = "The temperature in degrees Celsius.";

def answer_unit_question(question: str) -> str by llm(
    tools=[km_to_miles, kg_to_pounds, celsius_to_fahrenheit],
    max_react_iterations=5
);
sem answer_unit_question = "Answer a natural-language unit-conversion question. Use the available conversion tools to compute an accurate numeric answer, then explain the result in a short sentence.";
sem answer_unit_question.question = "The user's unit-conversion question.";

# Swap MockLLM for a real model and everything above/below is unchanged, e.g.:
#   import from jaclang.byllm.lib { Model }
#   glob llm: Model = Model(model_name="gpt-4o");
glob llm = MockLLM(outputs=[
    MockToolCall(tool=kg_to_pounds, args={"kg": 70.0}),
    "70 kg is about 154.32 pounds.",
    MockToolCall(tool=km_to_miles, args={"km": 42.0}),
    "42 km is about 26.10 miles.",
    MockToolCall(tool=celsius_to_fahrenheit, args={"celsius": 100.0}),
    "100 degrees Celsius is 212.00 degrees Fahrenheit.",
]);

with entry {
    print("=== Unit Conversion Assistant Demo ===\n");

    print("Plain Jac functions:");
    print(f"  10 km -> {km_to_miles(10.0):.2f} miles");
    print(f"  5 kg -> {kg_to_pounds(5.0):.2f} pounds");
    print(f"  0 C -> {celsius_to_fahrenheit(0.0):.2f} F");

    print("\nLLM-powered assistant (calls the functions above as tools):");

    questions = [
        "How many pounds is 70 kg?",
        "How many miles is 42 km?",
        "What is 100 degrees Celsius in Fahrenheit?",
    ];

    for q in questions {
        print(f"\nQ: {q}");
        print(f"A: {answer_unit_question(q)}");
    }
}
