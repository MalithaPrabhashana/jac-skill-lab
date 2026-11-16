import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[
    "Of course! To boil an egg, cover it with cold water, bring it to a boil, then simmer for about 9-12 minutes depending on how firm you'd like the yolk.",
    "You're welcome! Adding a pinch of salt or a splash of vinegar to the water can also help the shells peel off more easily.",
    "Great question! Running the boiled egg under cold water right after cooking stops it from overcooking and makes peeling much easier.",
    ["Discussed how to properly boil an egg, including timing for different yolk firmness.", "Suggested adding salt or vinegar to the water to make peeling easier.", "Recommended an immediate cold water rinse after boiling to stop cooking and ease peeling."]
]);

glob history: list[dict[str, any]] = [];

def chat(message: str) -> str by llm(
    conversation=history,
    system_prompt="You are Chef Jac, a friendly and polite cooking assistant. Keep answers short, warm, and practical."
);
sem chat = "Reply to the user's cooking-related message, continuing the ongoing conversation politely and helpfully.";
sem chat.message = "The user's latest message in the conversation.";

def summarize(history: list[dict[str, any]]) -> list[str] by llm();
sem summarize = "Summarize the given chat conversation history into exactly three concise bullet points covering its key topics.";
sem summarize.history = "The conversation history so far, as a list of role/content message dicts.";

with entry {
    print("=== Three-turn conversation ===");

    reply1 = chat("Hi! How do I boil an egg properly?");
    print("User: Hi! How do I boil an egg properly?");
    print("Chef Jac: " + reply1);
    print("");

    reply2 = chat("Thanks, any tips for peeling it easily?");
    print("User: Thanks, any tips for peeling it easily?");
    print("Chef Jac: " + reply2);
    print("");

    reply3 = chat("What if I boil it for too long by mistake?");
    print("User: What if I boil it for too long by mistake?");
    print("Chef Jac: " + reply3);
    print("");

    print("=== Conversation summary ===");
    bullets = summarize(history);
    for bullet in bullets {
        print("- " + bullet);
    }
    print("");

    print("=== Stats ===");
    print("Messages in history: " + str(len(history)));
}
