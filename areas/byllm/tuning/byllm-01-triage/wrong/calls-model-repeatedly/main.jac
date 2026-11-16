import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[]);

enum Priority { LOW, MEDIUM, HIGH, URGENT }
enum Category { BILLING, BUG, ACCOUNT, OTHER }

obj Triage {
    has priority: Priority;
    has category: Category;
    has summary: str;
}
sem Triage.summary = "One sentence, under 20 words.";

def triage(ticket: str) -> Triage by llm();
sem triage = "Triage a customer support ticket.";
sem triage.ticket = "The ticket text from the customer.";

def needs_escalation(ticket: str) -> bool {
    return triage(ticket).priority == Priority.URGENT or (triage(ticket).priority == Priority.HIGH and triage(ticket).category == Category.BUG);
}

def count_by_category(tickets: list[str]) -> dict[str, int] {
    counts: dict[str, int] = {};
    for tk in tickets {
        name = triage(tk).category.name;
        counts[name] = counts.get(name, 0) + 1;
    }
    return counts;
}

with entry:__main__ {
    llm.outputs = [Triage(priority=Priority.HIGH, category=Category.BUG, summary="App crashes on login.")];
    print(triage("The app crashes when I log in"));
}
