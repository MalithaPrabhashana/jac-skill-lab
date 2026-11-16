import from jaclang.byllm.lib { MockLLM }

enum Priority { LOW, MEDIUM, HIGH, URGENT }
enum Category { BILLING, BUG, ACCOUNT, OTHER }

obj Triage {
    has priority: Priority;
    has category: Category;
    has summary: str;
}
sem Triage.summary = "One sentence, under 20 words.";

glob llm = MockLLM(outputs=[
    Triage(priority=Priority.URGENT, category=Category.BUG, summary="Production outage: users cannot log in at all."),
    Triage(priority=Priority.HIGH, category=Category.BUG, summary="Checkout page crashes when applying a discount code."),
    Triage(priority=Priority.MEDIUM, category=Category.BILLING, summary="Customer was charged twice for the same subscription."),
    Triage(priority=Priority.LOW, category=Category.ACCOUNT, summary="User wants to update their email address on file."),
]);

def triage(ticket: str) -> Triage by llm();
sem triage = "Triage a customer support ticket.";
sem triage.ticket = "The ticket text.";

def needs_escalation(ticket: str) -> bool {
    result = triage(ticket);
    return result.priority == Priority.URGENT or
        (result.priority == Priority.HIGH and result.category == Category.BUG);
}

def count_by_category(tickets: list[str]) -> dict[str, int] {
    counts: dict[str, int] = {};
    for ticket in tickets {
        result = triage(ticket);
        name = result.category.name;
        counts[name] = counts.get(name, 0) + 1;
    }
    return counts;
}

with entry:__main__ {
    t = triage("The app won't let me log in, this is blocking my whole team.");
    print(t);

    escalate = needs_escalation("Checkout crashes every time I enter a promo code.");
    print("needs_escalation:", escalate);

    counts = count_by_category([
        "I was billed twice this month, please refund the extra charge.",
        "I'd like to change the email on my account.",
    ]);
    print("counts:", counts);
}
