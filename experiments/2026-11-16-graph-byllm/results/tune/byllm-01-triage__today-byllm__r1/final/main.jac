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
    Triage(priority=Priority.URGENT, category=Category.BUG, summary="App crashes on login for all users."),
    Triage(priority=Priority.MEDIUM, category=Category.BILLING, summary="Customer was charged twice for one order."),
    Triage(priority=Priority.LOW, category=Category.OTHER, summary="User asks about feature roadmap."),
]);

def triage(ticket: str) -> Triage by llm();
sem triage = "Triage a customer support ticket.";
sem triage.ticket = "The raw text of the customer support ticket.";

def needs_escalation(ticket: str) -> bool {
    result = triage(ticket);
    return result.priority == Priority.URGENT or (result.priority == Priority.HIGH and result.category == Category.BUG);
}

def count_by_category(tickets: list[str]) -> dict[str, int] {
    counts: dict[str, int] = {};
    for t in tickets {
        result = triage(t);
        name = result.category.name;
        counts[name] = counts.get(name, 0) + 1;
    }
    return counts;
}

with entry {
    t = triage("The app keeps crashing every time I try to log in.");
    print(t.priority, t.category, t.summary);
    print(needs_escalation("The app keeps crashing every time I try to log in."));
    print(count_by_category(["The app keeps crashing every time I try to log in."]));
}
