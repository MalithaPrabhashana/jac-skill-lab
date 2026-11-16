import from jaclang.byllm.lib { MockLLM, MockToolCall }

glob llm = MockLLM(outputs=[]);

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

def ask(question: str) -> str by llm(tools=[km_to_miles, kg_to_pounds, c_to_f]);
sem ask = "Answer a unit-conversion question, using the provided tools to compute the result.";
sem ask.question = "The user's unit-conversion question.";

def ask_all(questions: list[str]) -> list[str] {
    answers: list[str] = [];
    for question in questions {
        answers.append(ask(question));
    }
    return answers;
}

with entry:__main__ {
    llm.outputs = [
        MockToolCall(tool=km_to_miles, args={"km": 5.0}),
        "5 kilometers is approximately 3.11 miles.",
        MockToolCall(tool=c_to_f, args={"celsius": 100.0}),
        "100 degrees Celsius is 212 degrees Fahrenheit."
    ];
    questions = [
        "How many miles is 5 km?",
        "What is 100 Celsius in Fahrenheit?"
    ];
    answers = ask_all(questions);
    for answer in answers {
        print(answer);
    }
}
