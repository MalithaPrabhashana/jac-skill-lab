graph layers {
    main | model | chains | schedule;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    model ++> chains { Plan, Item, Task, Milestone, Waits }
    model ++> schedule { Plan, Item, PlanError, Waits }
    chains ++> schedule { loops, loop_text }
    schedule ++> main { schedule, show_day }
    chains ++> main {
        loop_if_waits,
        loops,
        loop_text,
        path_between,
        Step,
        blocked_by,
        impact,
        ready,
        unowned,
    }
    model ++> main {
        is_date,
        PlanError,
        Plan,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        Works,
        Waits,
    }
}
