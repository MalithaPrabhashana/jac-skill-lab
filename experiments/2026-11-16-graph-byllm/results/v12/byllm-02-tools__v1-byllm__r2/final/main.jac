import from jaclang.byllm.lib { MockLLM, MockToolCall }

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

glob llm = MockLLM(outputs=[
    MockToolCall(tool=km_to_miles, args={"km": 5.0}),
    "5 km is about 3.11 miles.",
    MockToolCall(tool=kg_to_pounds, args={"kg": 10.0}),
    "10 kg is about 22.05 pounds.",
    MockToolCall(tool=c_to_f, args={"celsius": 0.0}),
    "0 degrees Celsius is 32 degrees Fahrenheit."
]);

def ask(question: str) -> str by llm(tools=[km_to_miles, kg_to_pounds, c_to_f]);
sem ask = "Answer a unit-conversion question, using the conversion tools when needed.";
sem ask.question = "The user's unit-conversion question.";

def ask_all(questions: list[str]) -> list[str] {
    answers: list[str] = [];
    for question in questions {
        answers.append(ask(question));
    }
    return answers;
}

with entry {
    questions = [
        "How many miles is 5 km?",
        "How many pounds is 10 kg?",
        "What is 0 Celsius in Fahrenheit?"
    ];
    answers = ask_all(questions);
    for answer in answers {
        print(answer);
    }
}
