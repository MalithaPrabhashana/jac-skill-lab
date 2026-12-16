graph layers {
    main | chains | schedule | model;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    model ++> chains { Plan, Item, Task, Approval, Person, WaitsFor }
    chains ++> main {
        blocked_by,
        impact,
        reaches,
        ready,
        nearest_unowned,
        loop_if_waits,
        find_loops,
        loop_text,
    }
    model ++> schedule { Plan, Item, PlanError, WaitsFor }
    chains ++> schedule { find_loops, loop_text }
    schedule ++> main { build_timeline }
    model ++> main {
        Plan,
        PlanError,
        UsageError,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        WaitsFor,
        new_plan,
        load_plan,
        save_plan,
        parse_date,
        article,
    }
}
