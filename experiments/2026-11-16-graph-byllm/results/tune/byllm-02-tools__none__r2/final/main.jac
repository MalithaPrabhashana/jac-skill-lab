import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[
    "10 kilometers is about 6.21 miles.",
    "5 kilograms is about 11.02 pounds.",
    "100 degrees Celsius is 212 degrees Fahrenheit."
]);

"""Convert a distance in kilometers to miles."""
def km_to_miles(km: float) -> float {
    return km * 0.621371;
}

"""Convert a mass in kilograms to pounds."""
def kg_to_pounds(kg: float) -> float {
    return kg * 2.20462;
}

"""Convert a temperature in degrees Celsius to degrees Fahrenheit."""
def c_to_f(celsius: float) -> float {
    return celsius * 9.0 / 5.0 + 32.0;
}

def ask(question: str) -> str by llm(tools=[km_to_miles, kg_to_pounds, c_to_f]);

def ask_all(questions: list[str]) -> list[str] {
    result: list[str] = [];
    for q in questions {
        result.append(ask(q));
    }
    return result;
}

with entry {
    answers = ask_all([
        "Convert 10 km to miles.",
        "Convert 5 kg to pounds.",
        "Convert 100 C to Fahrenheit."
    ]);
    for a in answers {
        print(a);
    }
}
