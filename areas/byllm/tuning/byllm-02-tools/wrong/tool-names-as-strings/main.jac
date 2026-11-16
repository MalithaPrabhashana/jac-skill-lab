import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[]);

def km_to_miles(km: float) -> float {
    return km * 0.621371;
}
sem km_to_miles = "Convert kilometres to miles.";
sem km_to_miles.km = "Distance in kilometres.";

def kg_to_pounds(kg: float) -> float {
    return kg * 2.20462;
}
sem kg_to_pounds = "Convert kilograms to pounds.";
sem kg_to_pounds.kg = "Mass in kilograms.";

def c_to_f(celsius: float) -> float {
    return celsius * 9.0 / 5.0 + 32.0;
}
sem c_to_f = "Convert degrees Celsius to degrees Fahrenheit.";
sem c_to_f.celsius = "Temperature in degrees Celsius.";

def ask(question: str) -> str by llm(tools=["km_to_miles", "kg_to_pounds", "c_to_f"]);
sem ask = "Answer a unit-conversion question, using the conversion tools for the arithmetic.";
sem ask.question = "The user's question.";

def ask_all(questions: list[str]) -> list[str] {
    return [ask(q) for q in questions];
}

with entry:__main__ {
    print(km_to_miles(10.0));
}
