node Employee {
    has name: str;
}

edge Manages: Employee --> Employee {}

walker TeamSize {
    has seen: list[Employee] = [];

    can step with Employee entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        visit [->:Manages:->];
    }
}

def team_size(e: Employee) -> int {
    w = TeamSize();
    e spawn w;
    return len(w.seen) - 1;
}

def chain_of_command(e: Employee) -> list[Employee] {
    chain: list[Employee] = [];
    current = e;
    while True {
        managers = [current <-:Manages:<-];
        if len(managers) == 0 {
            break;
        }
        current = managers[0];
        chain.append(current);
    }
    return chain;
}

def reassign_manager(employee: Employee, new_manager: Employee) {
    del [edge employee <-:Manages:<-];
    new_manager +>:Manages:+> employee;
}

with entry:__main__ {
    ceo = Employee(name="Carol");
    vp_eng = Employee(name="Dave");
    vp_sales = Employee(name="Erin");
    eng1 = Employee(name="Frank");
    eng2 = Employee(name="Grace");
    sales1 = Employee(name="Heidi");

    ceo +>:Manages:+> vp_eng;
    ceo +>:Manages:+> vp_sales;
    vp_eng +>:Manages:+> eng1;
    vp_eng +>:Manages:+> eng2;
    vp_sales +>:Manages:+> sales1;

    print("=== Org Chart Demo ===\n");

    print("Team sizes (everyone below each employee):");
    for e in [ceo, vp_eng, vp_sales, eng1, eng2, sales1] {
        print(f"  {e.name}: {team_size(e)}");
    }

    print("\nChain of command for Frank (an engineer):");
    for m in chain_of_command(eng1) {
        print(f"  {m.name}");
    }

    print("\nMoving Grace from Dave's team to Erin's team...");
    reassign_manager(eng2, vp_sales);

    print("\nUpdated team sizes:");
    for e in [ceo, vp_eng, vp_sales, eng1, eng2, sales1] {
        print(f"  {e.name}: {team_size(e)}");
    }

    print("\nChain of command for Grace after the move:");
    for m in chain_of_command(eng2) {
        print(f"  {m.name}");
    }
}
