import from jaclang.byllm.lib { MockLLM, MockToolCall }

def km_to_miles(km: float) -> float {
    return km * 0.621371;
}

def kg_to_pounds(kg: float) -> float {
    return kg * 2.20462;
}

def c_to_f(celsius: float) -> float {
    return celsius * 9.0 / 5.0 + 32.0;
}

glob llm = MockLLM(outputs=[
    MockToolCall(tool=km_to_miles, args={"km": 10.0}),
    "10 kilometers is 6.21371 miles.",
    MockToolCall(tool=kg_to_pounds, args={"kg": 5.0}),
    "5 kilograms is 11.0231 pounds.",
    MockToolCall(tool=c_to_f, args={"celsius": 100.0}),
    "100 degrees Celsius is 212 degrees Fahrenheit."
]);

def ask(question: str) -> str by llm(tools=[km_to_miles, kg_to_pounds, c_to_f]);
sem ask = "Answers a user's unit-conversion question, calling the appropriate conversion tool when needed.";
sem ask.question = "A question about converting a value between units, possibly involving kilometers, miles, kilograms, pounds, or Celsius/Fahrenheit temperatures.";
sem km_to_miles = "Converts a distance from kilometers to miles.";
sem km_to_miles.km = "The distance in kilometers.";
sem kg_to_pounds = "Converts a mass from kilograms to pounds.";
sem kg_to_pounds.kg = "The mass in kilograms.";
sem c_to_f = "Converts a temperature from Celsius to Fahrenheit.";
sem c_to_f.celsius = "The temperature in degrees Celsius.";

def ask_all(questions: list[str]) -> list[str] {
    answers: list[str] = [];
    for question in questions {
        answers.append(ask(question));
    }
    return answers;
}

with entry {
    print(ask("How many miles is 10 kilometers?"));
    print(ask("How many pounds is 5 kilograms?"));
    print(ask("What is 100 Celsius in Fahrenheit?"));
}
