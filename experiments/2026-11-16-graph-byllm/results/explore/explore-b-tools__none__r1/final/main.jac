"""Unit-conversion assistant: ordinary Jac functions plus a byLLM tool-calling agent."""

import from jaclang.byllm.lib { MockLLM, MockToolCall }

glob tool_call_log: list[str] = [];

"""Convert a distance in kilometers to miles."""
def km_to_miles(km: float) -> float {
    result = km * 0.621371;
    tool_call_log.append(f"km_to_miles(km={km}) -> {result}");
    return result;
}

"""Convert a mass in kilograms to pounds."""
def kg_to_pounds(kg: float) -> float {
    result = kg * 2.20462;
    tool_call_log.append(f"kg_to_pounds(kg={kg}) -> {result}");
    return result;
}

"""Convert a temperature in Celsius to Fahrenheit."""
def celsius_to_fahrenheit(c: float) -> float {
    result = c * 9.0 / 5.0 + 32.0;
    tool_call_log.append(f"celsius_to_fahrenheit(c={c}) -> {result}");
    return result;
}

# Offline stand-in for a real model. Swap this line for e.g.
# `glob llm = Model(model_name="gpt-4o-mini");` to run against a real LLM --
# nothing else below needs to change.
glob llm = MockLLM(
    outputs=[
        MockToolCall(tool=km_to_miles, args={"km": 100}),
        MockToolCall(
            tool="finish_tool",
            args={"final_output": "100 km is approximately 62.14 miles."}
        ),
        MockToolCall(tool=kg_to_pounds, args={"kg": 70}),
        MockToolCall(
            tool="finish_tool",
            args={"final_output": "70 kg is approximately 154.32 pounds."}
        ),
        MockToolCall(tool=celsius_to_fahrenheit, args={"c": 100}),
        MockToolCall(
            tool="finish_tool",
            args={"final_output": "100 degrees Celsius is 212 degrees Fahrenheit."}
        )
    ]
);

def answer_unit_question(question: str) -> str by llm(
    tools=[km_to_miles, kg_to_pounds, celsius_to_fahrenheit]
);

with entry {
    print("=== Ordinary Jac conversion functions ===");
    print(f"10 km      -> {km_to_miles(10):.2f} miles");
    print(f"5 kg       -> {kg_to_pounds(5):.2f} pounds");
    print(f"0 degC     -> {celsius_to_fahrenheit(0):.2f} degF");

    tool_call_log.clear();

    print();
    print("=== Natural-language assistant (by llm, tool-calling) ===");
    questions = [
        "How many miles is 100 km?",
        "How many pounds is 70 kg?",
        "What is 100 degrees Celsius in Fahrenheit?"
    ];
    for question in questions {
        answer = answer_unit_question(question);
        print(f"Q: {question}");
        print(f"A: {answer}");
    }

    print();
    print("=== Proof: the assistant really invoked the conversion tools ===");
    for line in tool_call_log {
        print(" -", line);
    }
}
