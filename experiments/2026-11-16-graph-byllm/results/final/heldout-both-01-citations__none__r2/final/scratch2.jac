import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=['{"value": 1}', '{"value": 1}', '{"value": 1}', '{"value": 1}']);

enum Priority { LOW, MEDIUM, HIGH, URGENT }

sem Priority.LOW = "Low priority.";
sem Priority.MEDIUM = "Medium priority.";
sem Priority.HIGH = "High priority.";
sem Priority.URGENT = "Urgent priority.";

sem assess = "Assess the priority of a support ticket.";

def assess(ticket: str) -> Priority by llm();

with entry {
    print(assess("Checkout is down and customers are leaving!"));
}
