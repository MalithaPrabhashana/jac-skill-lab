import from jaclang.byllm.lib { MockLLM }

enum Team { BILLING, TECH, SALES }
sem Team.BILLING = "Billing: invoices, payments, charges, refunds.";
sem Team.TECH = "Technical support: bugs, errors, outages, software problems.";
sem Team.SALES = "Sales: pricing, upgrades, new purchases, demos.";

glob llm = MockLLM(outputs=[Team.BILLING, Team.TECH, Team.SALES, Team.TECH]);

def classify_ticket(text: str) -> Team by llm();
sem classify_ticket = "Classify a customer support ticket into the team that should handle it.";
sem classify_ticket.text = "The raw text of the support ticket.";

node Dispatcher {}

node TeamNode {
    has team: Team;
}

node Ticket {
    has text: str;
    has team: Team;
}

edge Handles: Dispatcher --> TeamNode {}
edge RoutedTo: TeamNode --> Ticket {}

walker RouteTicket {
    has text: str;
    has ticket: Ticket | None = None;

    can start with Dispatcher entry {
        assigned = classify_ticket(self.text);
        self.ticket = Ticket(text=self.text, team=assigned);
        for team_node in [here ->:Handles:-> [?:TeamNode]] {
            if team_node.team == assigned {
                visit team_node;
            }
        }
    }

    can arrive with TeamNode entry {
        if self.ticket {
            here +>:RoutedTo:+> self.ticket;
            print(f"Routed to {here.team.name}: \"{self.ticket.text}\"");
        }
    }
}

walker CountTickets {
    has counts: dict[str, int] = {};

    can start with Dispatcher entry {
        for team_node in [here ->:Handles:-> [?:TeamNode]] {
            self.counts[team_node.team.name] = len([team_node ->:RoutedTo:-> [?:Ticket]]);
        }
        report self.counts;
    }
}

with entry:__main__ {
    dispatcher = Dispatcher();
    root ++> dispatcher;

    billing = TeamNode(team=Team.BILLING);
    tech = TeamNode(team=Team.TECH);
    sales = TeamNode(team=Team.SALES);

    dispatcher +>:Handles:+> billing;
    dispatcher +>:Handles:+> tech;
    dispatcher +>:Handles:+> sales;

    tickets = [
        "I was charged twice for my last invoice, please refund me.",
        "The app crashes every time I try to upload a file.",
        "I'd like to upgrade to the enterprise plan, can you send pricing?",
        "Getting a 500 error when I try to log in."
    ];

    print("=== Routing tickets ===");
    for t in tickets {
        dispatcher spawn RouteTicket(text=t);
    }

    print("\n=== Ticket counts per team ===");
    result = dispatcher spawn CountTickets();
    counts = result.reports[0] if result.reports else {};
    for team_name in counts {
        print(f"{team_name}: {counts[team_name]} ticket(s)");
    }
}
