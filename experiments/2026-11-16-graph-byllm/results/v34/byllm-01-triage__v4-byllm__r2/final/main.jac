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

def needs_escalation(ticket: str) -> bool {
    result = triage(ticket);
    if result.priority == Priority.URGENT {
        return True;
    }
    if result.priority == Priority.HIGH and result.category == Category.BUG {
        return True;
    }
    return False;
}

def count_by_category(tickets: list[str]) -> dict[str, int] {
    counts: dict[str, int] = {};
    for ticket in tickets {
        result = triage(ticket);
        name: str = result.category.name;
        counts[name] = counts.get(name, 0) + 1;
    }
    return counts;
}

with entry:__main__ {
    llm.outputs = [
        Triage(priority=Priority.URGENT, category=Category.BUG, summary="Production outage blocking all users from logging in."),
        Triage(priority=Priority.HIGH, category=Category.BUG, summary="App crashes repeatedly when uploading large files."),
        Triage(priority=Priority.MEDIUM, category=Category.BILLING, summary="Customer was charged twice for the same subscription."),
        Triage(priority=Priority.LOW, category=Category.ACCOUNT, summary="User wants to update their display name."),
        Triage(priority=Priority.HIGH, category=Category.BUG, summary="App crashes repeatedly when uploading large files."),
    ];

    sample = "I was logged out and now the whole site is down for everyone!";
    result = triage(sample);
    print(result);
    print(needs_escalation(sample));

    tickets = [
        "App crashes repeatedly when uploading large files.",
        "Customer was charged twice for the same subscription.",
        "User wants to update their display name.",
    ];
    print(count_by_category(tickets));
}
