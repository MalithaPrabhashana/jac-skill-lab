import from jaclang.byllm.lib { MockLLM }

enum Priority { LOW, MEDIUM, HIGH, URGENT }
sem Priority.LOW = "Minor issue, no real impact; can be handled whenever convenient.";
sem Priority.MEDIUM = "Noticeable issue that affects the user but has a workaround or limited impact.";
sem Priority.HIGH = "Significant issue blocking normal use of the product; needs prompt attention.";
sem Priority.URGENT = "Critical issue causing major damage, data loss, security risk, or total outage; needs immediate attention.";

enum Category { BILLING, BUG, ACCOUNT, OTHER }
sem Category.BILLING = "Payments, invoices, refunds, subscriptions, or pricing questions.";
sem Category.BUG = "Something in the product is broken, crashing, or not working as designed.";
sem Category.ACCOUNT = "Login, password, access, permissions, or account settings issues.";
sem Category.OTHER = "Anything that does not clearly fit billing, bug, or account categories.";

obj Triage {
    has priority: Priority;
    has category: Category;
    has summary: str;
}
sem Triage = "The triage result for a single support ticket.";
sem Triage.priority = "How urgently the ticket needs to be handled.";
sem Triage.category = "Which area of the product the ticket is about.";
sem Triage.summary = "A one-line (under 15 words) summary of the ticket's issue.";

glob llm = MockLLM(outputs=[
    Triage(priority=Priority.URGENT, category=Category.BUG, summary="Production checkout crashes for all users on payment submit."),
    Triage(priority=Priority.MEDIUM, category=Category.BILLING, summary="Customer was double-charged for their monthly subscription."),
    Triage(priority=Priority.LOW, category=Category.ACCOUNT, summary="User wants to know how to change their display name.")
]);

def triage_ticket(text: str) -> Triage by llm();
sem triage_ticket = "Read a customer support ticket and triage it by assigning a priority, a category, and writing a short summary.";
sem triage_ticket.text = "The raw text of the support ticket submitted by a customer.";

with entry {
    tickets = [
        "HELP! Our site's checkout page crashes with a 500 error every time any customer tries to pay. We are losing sales right now!",
        "Hi, I noticed I was charged twice for my monthly plan this billing cycle. Can you please refund the duplicate charge?",
        "Hey, quick question - how do I change the display name on my profile? Not urgent, just curious."
    ];

    for ticket in tickets {
        result = triage_ticket(ticket);
        print("Ticket: " + ticket);
        print("  Priority: " + str(result.priority));
        print("  Category: " + str(result.category));
        print("  Summary: " + result.summary);
        print("");
    }
}
