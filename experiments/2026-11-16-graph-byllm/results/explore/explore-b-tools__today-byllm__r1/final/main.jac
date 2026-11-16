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

def celsius_to_fahrenheit(celsius: float) -> float {
    return celsius * 9.0 / 5.0 + 32.0;
}
sem celsius_to_fahrenheit = "Convert a temperature in degrees Celsius to Fahrenheit.";
sem celsius_to_fahrenheit.celsius = "Temperature in degrees Celsius.";

glob llm = MockLLM(outputs=[
    MockToolCall(tool=kg_to_pounds, args={"kg": 70.0}),
    "70 kg is about 154.32 pounds."
]);

def answer_question(question: str) -> str by llm(
    tools=[km_to_miles, kg_to_pounds, celsius_to_fahrenheit]
);
sem answer_question = "Answer a natural-language unit-conversion question for the user. Call one of the available conversion tools to compute an accurate result, then explain it in plain English.";
sem answer_question.question = "The user's natural-language unit-conversion question.";

with entry {
    print("Plain function calls:");
    print("  10 km =", km_to_miles(10.0), "miles");
    print("  5 kg =", kg_to_pounds(5.0), "pounds");
    print("  0 C =", celsius_to_fahrenheit(0.0), "F");

    print();
    question = "How many pounds is 70 kg?";
    print("Assistant question:", question);
    answer = answer_question(question);
    print("Assistant answer:  ", answer);
}
