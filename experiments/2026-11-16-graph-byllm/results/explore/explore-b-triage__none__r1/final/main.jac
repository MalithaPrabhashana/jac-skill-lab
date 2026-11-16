"""Support-ticket triage helper, backed by an LLM via byLLM.

Swap `MockLLM` below for `Model(model_name="gpt-4o-mini")` (or any other
litellm-supported model) to run this against a real LLM -- the rest of the
code is unchanged either way.
"""

import from jaclang.byllm.lib { MockLLM }

"""How urgently a support ticket needs to be handled."""
enum Priority {
    LOW,
    MEDIUM,
    HIGH,
    URGENT
}

sem Priority.LOW = "No real urgency; can be handled whenever convenient, e.g. a minor cosmetic issue or a general question.";
sem Priority.MEDIUM = "A real but non-blocking problem that should be handled within the normal support queue.";
sem Priority.HIGH = "A significant problem that is actively blocking or hurting the customer and needs prompt attention.";
sem Priority.URGENT = "A critical, time-sensitive problem such as an outage, data loss, security issue, or billing error affecting money already charged. Needs immediate attention.";

"""Which part of the product or business a support ticket is about."""
enum Category {
    BILLING,
    BUG,
    ACCOUNT,
    OTHER
}

sem Category.BILLING = "About invoices, payments, charges, subscriptions, pricing, or refunds.";
sem Category.BUG = "About broken functionality: errors, crashes, or behavior that does not match what the product is supposed to do.";
sem Category.ACCOUNT = "About logging in, account access, passwords, or user profile/settings.";
sem Category.OTHER = "Does not clearly fit billing, bug, or account -- e.g. feature requests or general questions.";

"""The result of triaging a single support ticket."""
obj TriageResult {
    has priority: Priority,
        category: Category,
        summary: str;
}

sem TriageResult.priority = "How urgently this ticket needs to be handled.";
sem TriageResult.category = "Which part of the product or business this ticket is about.";
sem TriageResult.summary = "A one-line summary (under 15 words) of what the customer is reporting or asking for.";

glob llm = MockLLM(
    outputs=[
        TriageResult(
            priority=Priority.URGENT,
            category=Category.BILLING,
            summary="Customer was double-charged for their subscription and wants a refund."
        ),
        TriageResult(
            priority=Priority.MEDIUM,
            category=Category.BUG,
            summary="App crashes when uploading a profile picture larger than 2MB."
        ),
        TriageResult(
            priority=Priority.HIGH,
            category=Category.ACCOUNT,
            summary="Customer is locked out of their account after two password resets."
        )
    ]
);
# For a real model instead of the offline mock above, use e.g.:
#     glob llm = Model(model_name="gpt-4o-mini");
# (import it with: import from jaclang.byllm.lib { Model })

"""Read a raw customer support ticket and triage it: decide how urgent it is,
which category it belongs to, and summarize the customer's problem in one line."""
def triage_ticket(ticket_text: str) -> TriageResult by llm();

sem triage_ticket.ticket_text = "The raw text of the support ticket exactly as the customer submitted it.";

with entry {
    sample_tickets = [
        "I was charged twice for my subscription this month and I need a refund "
        "right away, this is unacceptable!",

        "The app crashes every single time I try to upload a profile picture "
        "that's bigger than 2MB.",

        "I can't log into my account even though I've reset my password twice "
        "today. Please help, I need to get in."
    ];

    print("=== Support Ticket Triage Demo ===\n");
    for (i, ticket_text) in enumerate(sample_tickets) {
        result = triage_ticket(ticket_text);
        print(f"Ticket {i + 1}: {ticket_text}");
        print(f"  Priority: {result.priority.name}");
        print(f"  Category: {result.category.name}");
        print(f"  Summary:  {result.summary}");
        print("");
    }
}
