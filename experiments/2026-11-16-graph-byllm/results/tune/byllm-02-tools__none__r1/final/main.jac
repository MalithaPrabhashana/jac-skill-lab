import from jaclang.byllm.lib { MockLLM, MockToolCall }

glob llm = MockLLM(outputs=[
    MockToolCall(tool="km_to_miles", args={"km": 5.0}),
    "5 km is about 3.11 miles.",
    MockToolCall(tool="kg_to_pounds", args={"kg": 10.0}),
    "10 kg is about 22.05 pounds.",
    MockToolCall(tool="c_to_f", args={"celsius": 100.0}),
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

"""Answer a unit-conversion question, calling the km/kg/Celsius conversion
tools whenever the question needs one of them."""
def ask(question: str) -> str by llm(tools=[km_to_miles, kg_to_pounds, c_to_f]);

"""Answer each question in `questions`, in order, using `ask`."""
def ask_all(questions: list[str]) -> list[str] {
    answers: list[str] = [];
    for q in questions {
        answers.append(ask(q));
    }
    return answers;
}

with entry {
    demo_questions = [
        "How many miles is 5 km?",
        "How many pounds is 10 kg?",
        "What is 100 degrees Celsius in Fahrenheit?"
    ];
    for answer in ask_all(demo_questions) {
        print(answer);
    }
}
