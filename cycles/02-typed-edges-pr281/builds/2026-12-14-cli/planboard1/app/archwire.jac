graph layers {
    main | schedule | chains | plan;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    schedule ++> main { Timeline, schedule }
    chains ++> schedule { loops, loop_text }
    plan ++> schedule {
        Item,
        Plan,
        PlanError,
        is_done,
        waits_for,
        waited_on_by,
        wait_edge,
        by_name,
    }
    chains ++> main {
        Hop,
        blocked_by,
        impact,
        ready,
        unowned,
        loop_if_waits,
        loops,
        loop_text,
        tangles,
    }
    plan ++> chains {
        Item,
        Task,
        Approval,
        Milestone,
        Plan,
        is_done,
        lead_of,
        approver_of,
        waits_for,
        waited_on_by,
        by_name,
    }
    plan ++> main {
        Plan,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Waits,
        Leads,
        PlanError,
        UsageError,
        load_plan,
        save_plan,
        new_plan,
        parse_date,
        is_done,
        lead_of,
        helpers_of,
        approver_of,
        waits_for,
        waited_on_by,
        wait_edge,
        teams_of,
        members_of,
        role_on,
    }
}
