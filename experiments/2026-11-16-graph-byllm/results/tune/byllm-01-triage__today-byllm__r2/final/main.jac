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
    Triage(priority=Priority.URGENT, category=Category.BUG, summary="Users cannot log in; critical outage affecting all accounts."),
    Triage(priority=Priority.HIGH, category=Category.BUG, summary="App crashes repeatedly when uploading large files."),
    Triage(priority=Priority.MEDIUM, category=Category.BILLING, summary="Customer disputes a duplicate charge on their invoice."),
    Triage(priority=Priority.LOW, category=Category.ACCOUNT, summary="User requests help resetting their account password."),
]);

def triage(ticket: str) -> Triage by llm();
sem triage = "Triage a customer support ticket.";
sem triage.ticket = "The customer support ticket text.";

def needs_escalation(ticket: str) -> bool {
    result = triage(ticket);
    return result.priority == Priority.URGENT or
        (result.priority == Priority.HIGH and result.category == Category.BUG);
}

def count_by_category(tickets: list[str]) -> dict[str, int] {
    counts: dict[str, int] = {};
    for t in tickets {
        result = triage(t);
        key = result.category.name;
        if key in counts {
            counts[key] += 1;
        } else {
            counts[key] = 1;
        }
    }
    return counts;
}

with entry {
    print(needs_escalation("Everything is down, nobody can log in!"));
    print(count_by_category([
        "App crashes when uploading large files.",
        "I was charged twice this month.",
        "Please help me reset my password."
    ]));
}
