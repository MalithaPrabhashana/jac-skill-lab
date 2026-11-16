"""Ticket router: graph topology + byLLM classification."""

import from jaclang.byllm.lib { MockLLM }

enum Team: int {
    BILLING = 1,
    TECH = 2,
    SALES = 3,
}
sem Team.BILLING = "Billing, invoices, payments, refunds, subscription charges.";
sem Team.TECH = "Technical problems: bugs, errors, crashes, things not working.";
sem Team.SALES = "Sales inquiries: pricing, upgrades, new purchases, demos.";

# Swap this single line for a real provider (e.g. Model(model_name="gpt-4o"))
# and everything below runs unchanged.
glob llm = MockLLM(outputs=[
    Team.BILLING,
    Team.TECH,
    Team.SALES,
    Team.TECH,
]);

def classify_team(ticket_text: str) -> Team by llm();
sem classify_team = "Classify which support team should handle this ticket.";
sem classify_team.ticket_text = "The raw text of the support ticket.";

node Dispatcher {}

node TeamNode {
    has team: Team;
}

node Ticket {
    has text: str;
    has team: Team;
    has id: int = 0;
}

edge Offers: Dispatcher --> TeamNode {}
edge Assigned: TeamNode --> Ticket {}

obj TeamCount {
    has team: Team;
    has count: int;
}

walker TicketRouter {
    has ticket: Ticket;

    can route with Dispatcher entry {
        visit [here ->:Offers:-> [?:TeamNode, team == self.ticket.team]];
    }

    can attach with TeamNode entry {
        here +>:Assigned:+> self.ticket;
        print(f"routed ticket #{self.ticket.id} -> {here.team.name} :: \"{self.ticket.text}\"");
    }
}

walker CountTickets {
    has counts: list[TeamCount] = [];

    can start with Dispatcher entry {
        visit [here ->:Offers:->];
    }

    can tally with TeamNode entry {
        self.counts.append(TeamCount(team=here.team, count=len([here ->:Assigned:->])));
    }
}

with entry:__main__ {
    dispatcher = Dispatcher();
    root ++> dispatcher;

    billing_team = TeamNode(team=Team.BILLING);
    tech_team = TeamNode(team=Team.TECH);
    sales_team = TeamNode(team=Team.SALES);

    dispatcher +>:Offers:+> billing_team;
    dispatcher +>:Offers:+> tech_team;
    dispatcher +>:Offers:+> sales_team;

    ticket_texts = [
        "My credit card was charged twice for this month's subscription.",
        "The app crashes every time I try to upload a photo.",
        "Can I get a demo of the enterprise plan before upgrading?",
        "I'm getting a 500 error when saving my settings.",
    ];

    print("--- classifying and routing tickets ---");
    i = 1;
    for text in ticket_texts {
        team = classify_team(text);
        ticket = Ticket(text=text, team=team, id=i);
        dispatcher spawn TicketRouter(ticket=ticket);
        i += 1;
    }

    print("--- ticket counts per team ---");
    result = dispatcher spawn CountTickets();
    for tc in result.counts {
        print(f"{tc.team.name}: {tc.count} ticket(s)");
    }
}
