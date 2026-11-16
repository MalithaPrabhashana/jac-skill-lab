import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[
    "62.1371 miles",
    "5.0 kilograms is about 11.0231 pounds.",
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
sem ask = "Answer a unit-conversion question. Use the available tools to perform any needed conversion between kilometers and miles, kilograms and pounds, or Celsius and Fahrenheit, and reply with a clear, human-readable answer.";
sem ask.question = "A question asking for a unit conversion.";

def ask_all(questions: list[str]) -> list[str] {
    answers: list[str] = [];
    for question in questions {
        answers.append(ask(question));
    }
    return answers;
}

with entry {
    print(ask("How many miles is 100 km?"));
    print(ask_all(["Convert 5 kg to pounds.", "What is 100 C in Fahrenheit?"]));
}
