graph layers {
    main | cli | commands | schedule | calendar | chains | store | model;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    cli ++> main { run_cli }
    model ++> cli { Plan, PlanError }
    store ++> cli { read_plan, write_plan, fresh_plan, is_good_name, parse_day }
    commands ++> cli {
        add_task,
        add_approval,
        add_milestone,
        add_person,
        add_team,
        join_team,
        leave_team,
        mark_done,
        add_holidays,
        remove_holidays,
        list_items,
        list_people,
        list_teams,
        list_holidays,
        show_item,
        show_person,
        show_team,
        assign,
        unassign,
        add_wait,
        remove_wait,
        show_blocked_by,
        show_impact,
        show_ready,
        show_unowned,
        show_schedule,
        problems_in,
    }
    schedule ++> commands { schedule_of, start_day, finish_day, end_day }
    calendar ++> commands { calendar_from, day_text }
    calendar ++> schedule { Calendar }
    store ++> commands { parse_day, Loaded }
    chains ++> schedule { loops_in, loop_text }
    model ++> schedule {
        Plan,
        Item,
        PlanError,
        items_of,
        is_done,
        prerequisites,
        dependents,
        duration_of,
        waits_of,
        waiters_of,
        wait_target,
        wait_source,
    }
    chains ++> commands {
        blocked_by,
        impact,
        ready_items,
        nearest_unowned,
        loop_if_waits,
        loops_in,
        loop_text,
    }
    model ++> chains {
        Plan,
        Item,
        Milestone,
        prerequisites,
        dependents,
        is_done,
        owner_of,
        items_of,
    }
    model ++> commands {
        Plan,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        PlanError,
        HasItem,
        HasPerson,
        HasTeam,
        Member,
        Leads,
        Helps,
        Approves,
        kind_of,
        duration_of,
        is_done,
        status_of,
        lead_of,
        helpers_of,
        approver_of,
        items_of,
        people_of,
        teams_of,
        item_named,
        person_named,
        team_named,
        find_item,
        find_person,
        find_team,
        WaitsFor,
        waits_of,
        waiters_of,
        wait_target,
        wait_source,
    }
    model ++> store {
        Plan,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        PlanError,
        HasItem,
        HasPerson,
        HasTeam,
        Member,
        Leads,
        Helps,
        Approves,
        WaitsFor,
        kind_of,
        lead_of,
        helpers_of,
        approver_of,
        items_of,
        people_of,
        teams_of,
        item_named,
        person_named,
        team_named,
        waits_of,
        wait_target,
    }
    include store ++> chains { build_plan }
    include model ++> chains { find_item }
    include store ++> schedule { build_plan }
    include model ++> schedule { find_item }
    include calendar ++> schedule { calendar_from }
}
