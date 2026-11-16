node Employee {
    has name: str;
    has title: str = "";
}

edge Manages: Employee --> Employee {}

walker TeamSize {
    has total: int = 0;
    has is_origin: bool = True;

    can tally with Employee entry {
        if self.is_origin {
            self.is_origin = False;
        } else {
            self.total += 1;
        }
        visit [->:Manages:->];
    }
}

def chain_of_command(emp: Employee) -> list[str] {
    chain: list[str] = [emp.name];
    current = emp;
    while True {
        managers = [current <-:Manages:<-];
        if not managers {
            break;
        }
        current = managers[0];
        chain.append(current.name);
    }
    return chain;
}

def reassign_manager(emp: Employee, new_manager: Employee) {
    del [edge emp <-:Manages:<-];
    new_manager +>:Manages:+> emp;
}

with entry:__main__ {
    ceo = Employee(name="Carol", title="CEO");
    vp_eng = Employee(name="Erin", title="VP Engineering");
    vp_sales = Employee(name="Sam", title="VP Sales");
    mgr_a = Employee(name="Alice", title="Eng Manager A");
    mgr_b = Employee(name="Bob", title="Eng Manager B");
    dev1 = Employee(name="Dave", title="Developer");
    dev2 = Employee(name="Dina", title="Developer");
    dev3 = Employee(name="Ed", title="Developer");
    sales1 = Employee(name="Sue", title="Sales Rep");

    ceo +>:Manages:+> vp_eng;
    ceo +>:Manages:+> vp_sales;
    vp_eng +>:Manages:+> mgr_a;
    vp_eng +>:Manages:+> mgr_b;
    mgr_a +>:Manages:+> dev1;
    mgr_a +>:Manages:+> dev2;
    mgr_b +>:Manages:+> dev3;
    vp_sales +>:Manages:+> sales1;

    print("=== Team sizes ===");
    for emp in [ceo, vp_eng, mgr_a, mgr_b, dev1] {
        result = emp spawn TeamSize();
        print(f"{emp.name} ({emp.title}): {result.total} people under them");
    }

    print("\n=== Chain of command ===");
    print(f"{dev3.name}: {' -> '.join(chain_of_command(dev3))}");
    print(f"{mgr_a.name}: {' -> '.join(chain_of_command(mgr_a))}");

    print("\n=== Moving Ed from Bob to Alice ===");
    reassign_manager(dev3, mgr_a);
    print(f"{dev3.name} new chain of command: {' -> '.join(chain_of_command(dev3))}");

    for emp in [mgr_a, mgr_b] {
        result = emp spawn TeamSize();
        print(f"{emp.name} ({emp.title}): {result.total} people under them");
    }
}
