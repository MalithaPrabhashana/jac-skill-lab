graph layers {
    main | cli | audit | timeline | chains | model | workdays;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    workdays ++> model { is_date }
    workdays ++> cli { is_date }
    workdays ++> timeline { Calendar, parse_date }
    model ++> timeline {
        PlanError,
        Item,
        WaitsFor,
        project,
        items,
        is_open,
        duration_of,
        waited_by,
        wait_source,
    }
    chains ++> timeline { loops, loop_text }
    timeline ++> cli { Timeline, schedule }
    model ++> cli {
        PlanError,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        WaitsFor,
        Leads,
        Helps,
        Approves,
        MemberOf,
        Loaded,
        kind_of,
        duration_of,
        is_done,
        is_open,
        lead_of,
        helpers_of,
        approver_of,
        items,
        people,
        teams,
        find_item,
        find_person,
        find_team,
        waits_for,
        waited_by,
        wait_source,
        wait_target,
        new_project,
        load_file,
        save_file,
    }
    model ++> chains { Item, Task, WaitsFor, Leads, items, is_open, is_done }
    chains ++> cli {
        Reached,
        blocked_by,
        impact_of,
        ready_items,
        unowned_behind,
        loop_if_waits,
        cycle_through,
        loop_text,
    }
    model ++> audit { Loaded }
    chains ++> audit { loops, loop_text }
    audit ++> cli { problems_in }
    include model ++> chains { Loaded, load_data, find_item }
    include model ++> timeline { load_data, find_item }
    include model ++> audit { load_data }
    include model ++> cli { load_data }
    cli ++> main { run }
}
