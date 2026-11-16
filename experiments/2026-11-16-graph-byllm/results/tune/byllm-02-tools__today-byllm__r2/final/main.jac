import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[
    "10 km is about 6.21 miles.",
    "5 kg is about 11.02 pounds.",
    "100 degrees Celsius is 212 degrees Fahrenheit."
]);

def km_to_miles(km: float) -> float {
    return km * 0.621371;
}
sem km_to_miles = "Convert a distance from kilometers to miles.";
sem km_to_miles.km = "The distance in kilometers to convert.";

def kg_to_pounds(kg: float) -> float {
    return kg * 2.20462;
}
sem kg_to_pounds = "Convert a mass from kilograms to pounds.";
sem kg_to_pounds.kg = "The mass in kilograms to convert.";

def c_to_f(celsius: float) -> float {
    return celsius * 9.0 / 5.0 + 32.0;
}
sem c_to_f = "Convert a temperature from degrees Celsius to degrees Fahrenheit.";
sem c_to_f.celsius = "The temperature in degrees Celsius to convert.";

def ask(question: str) -> str by llm(
    tools=[km_to_miles, kg_to_pounds, c_to_f]
);
sem ask = "Answer the user's unit-conversion question in a short sentence. Use the km_to_miles, kg_to_pounds, and c_to_f tools to perform any matching conversion instead of computing it yourself.";
sem ask.question = "The user's question about converting between kilometers/miles, kilograms/pounds, or Celsius/Fahrenheit.";

def ask_all(questions: list[str]) -> list[str] {
    answers: list[str] = [];
    for q in questions {
        answers.append(ask(q));
    }
    return answers;
}

with entry {
    print(ask("How many miles is 10 km?"));
    print(ask_all(["How many pounds is 5 kg?", "What is 100 C in Fahrenheit?"]));
}
