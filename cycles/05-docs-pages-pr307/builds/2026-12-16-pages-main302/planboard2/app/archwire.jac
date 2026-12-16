graph layers {
    main | cli | schedule | chains | plan;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    cli ++> main { execute }
    schedule ++> cli { Schedule, make_schedule }
    chains ++> schedule { find_loops, loop_text }
    plan ++> schedule {
        Item,
        PlanError,
        project,
        parse_day,
        wait_link,
        waits_on,
        waited_by,
        items,
        is_open,
    }
    chains ++> cli {
        Step,
        find_loops,
        would_loop,
        blocked_by,
        impact_of,
        nearest_unowned,
        ready_items,
        loop_text,
    }
    plan ++> chains {
        Item,
        Milestone,
        waits_on,
        waited_by,
        is_done,
        is_open,
        owner_of,
        items,
        wait_link,
    }
    include plan ++> schedule | chains { load_text, find_item }
    plan ++> cli {
        project,
        PlanError,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        Approves,
        Leads,
        Helps,
        WaitsFor,
        load_plan,
        save_plan,
        add_person,
        add_team,
        find_person,
        find_team,
        find_item,
        add_item,
        add_holiday,
        new_plan,
        join_team,
        waits_on,
        waited_by,
        wait_link,
        is_open,
        is_done,
        approver_of,
        lead_of,
        helpers_of,
        items,
        people,
        teams,
        members_of,
        teams_of,
        parse_day,
    }
}
