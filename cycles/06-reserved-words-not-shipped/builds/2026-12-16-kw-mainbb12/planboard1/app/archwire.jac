graph layers {
    main | commands | schedule | chains | store | model;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    model ++> store {
        Plan,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        Member,
        Works,
        WaitsFor,
        PlanError,
        LEAD,
        HELPER,
        APPROVER,
        find_person,
        find_team,
        find_item,
        members_of,
        waits_on,
        items_of,
        kind_of,
        lead_of,
        people_on,
        owner_of,
        wait_link,
        people_of,
        teams_of,
    }
    model ++> commands {
        Plan,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        Member,
        Works,
        PlanError,
        APPROVER,
        find_person,
        find_team,
        find_item,
        person_named,
        team_named,
        item_named,
        members_of,
        teams_with,
        items_of,
        people_of,
        teams_of,
        kind_of,
        owner_of,
        is_done,
        WaitsFor,
        LEAD,
        HELPER,
        lead_of,
        people_on,
        waits_on,
        waited_by,
        wait_link,
        roles_of,
        by_name,
    }
    model ++> main { PlanError }
    model ++> chains {
        Plan,
        Item,
        Milestone,
        WaitsFor,
        items_of,
        waits_on,
        is_done,
        owner_of,
        by_name,
    }
    model ++> schedule {
        Plan,
        Item,
        PlanError,
        items_of,
        waits_on,
        waited_by,
        wait_link,
        is_done,
        duration_of,
        by_name,
    }
    store ++> schedule { parse_day }
    include store ++> chains { plan_from }
    include store ++> schedule { plan_from }
    chains ++> schedule { loops, loop_text }
    schedule ++> commands { plan_schedule }
    chains ++> commands {
        loops,
        loop_text,
        path_between,
        Step,
        blockers,
        impacted,
        ready_items,
        unowned_before,
    }
    store ++> commands { Loaded, read_plan, write_plan, new_plan, parse_day }
    commands ++> main {
        Session,
        init_plan,
        add_person,
        add_team,
        join_team,
        add_item,
        mark_done,
        add_holiday,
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
        UsageError,
        check_plan,
    }
}
