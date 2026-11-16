import inspect;
import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=['{"value": 1}']);

enum Priority { LOW, MEDIUM, HIGH, URGENT }

sem assess = "Assess the priority of a support ticket.";

def assess(ticket: str) -> Priority by llm();

with entry {
    try {
        print(assess("test"));
    } except Exception as e {
        cur: any = e;
        while cur is not None {
            tb = cur.__traceback__;
            while tb is not None {
                code = tb.tb_frame.f_code;
                if "_unwrap_from_object" in code.co_name or "json_to_instance" in code.co_name {
                    print("=== " + code.co_name + " ===");
                    print(inspect.getsource(code));
                    print("locals:", tb.tb_frame.f_locals);
                }
                tb = tb.tb_next;
            }
            cur = cur.__cause__;
        }
    }
}
