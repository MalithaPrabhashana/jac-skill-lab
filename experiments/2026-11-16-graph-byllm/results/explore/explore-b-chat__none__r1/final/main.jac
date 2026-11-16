"""A small multi-turn chat helper, built on byLLM.

Swap `llm` for a real `Model(model_name=...)` and the `chat`/`summarize`
functions below work unchanged -- MockLLM is only used here so the demo
runs offline, with no API key.
"""

import from jaclang.byllm.lib { MockLLM }

glob SYSTEM_PROMPT: str = (
    "You are a polite, friendly cooking assistant. Keep answers short, "
    "warm and practical."
);

glob llm = MockLLM(
    outputs=[
        "Of course! I'd love to help you put dinner together tonight. "
        "What ingredients do you have on hand?",
        "A simple way: boil well-salted water, cook the pasta until just "
        "al dente, then toss it straight into a warm sauce with a splash "
        "of the starchy pasta water to bring it together.",
        "You're very welcome! Enjoy your meal, and feel free to come back "
        "any time you'd like another recipe.",
        [
            "The user asked for help cooking an easy dinner.",
            "The assistant explained how to cook simple pasta: boil, "
            "salt, cook al dente, then toss with sauce and pasta water.",
            "The conversation ended with the user thanking the assistant."
        ]
    ]
);

glob history: list[dict[str, any]] = [];

"""One turn of the conversation. `history` is shared across calls, so the
model sees everything said so far."""
def chat(message: str) -> str by llm(conversation=history, system_prompt=SYSTEM_PROMPT);

"""Summarise `conversation` so far into exactly three bullet points."""
def summarize(conversation: list[dict[str, any]]) -> list[str] by llm();

with entry {
    turns = [
        "Hi! Can you help me put together an easy dinner tonight?",
        "What's a simple way to cook pasta?",
        "Thanks, that's really helpful!"
    ];

    for message in turns {
        reply = chat(message);
        print(f"User: {message}");
        print(f"Assistant: {reply}\n");
    }

    print("Summary of the conversation:");
    for point in summarize(history) {
        print(f"- {point}");
    }

    print(f"\nConversation history now holds {len(history)} messages.");
}
