graph layers {
    main | schedule | chains | store | model;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    include model ++> schedule {
        new_project,
        add_holiday,
        add_task,
        add_person,
        add_approval,
        add_milestone,
        add_wait,
        mark_done,
    }
    include chains ++> schedule { safe_wait }
    include model ++> chains {
        add_task,
        add_milestone,
        add_person,
        add_approval,
        mark_done,
        assign,
    }
    model ++> schedule {
        Item,
        PlanError,
        project,
        parse_day,
        items,
        is_done,
        duration,
        waits_of,
        waited_on_by,
        find_item,
    }
    schedule ++> main { Schedule, make_schedule, parse_slip }
    chains ++> schedule { find_loops, loop_text }
    model ++> chains {
        Item,
        WaitsFor,
        PlanError,
        add_wait,
        is_done,
        Task,
        lead_of,
        Approval,
        approver_of,
        items,
        Milestone,
        waits_of,
    }
    chains ++> main {
        loop_through,
        find_loops,
        loop_text,
        safe_wait,
        Reach,
        blocked_by,
        impact,
        ready,
        unowned,
    }
    model ++> store {
        PlanError,
        MemberOf,
        Leads,
        Helps,
        Approves,
        WaitsFor,
        Item,
        Project,
        person_named,
        Person,
        team_named,
        Team,
        teams_of,
        item_named,
        Task,
        Approval,
        Milestone,
        lead_of,
        helpers_of,
        project,
        people,
        teams,
        members_of,
        items,
        kind_of,
        approver_of,
        waits_of,
        clear_plan,
    }
    model ++> main {
        PlanError,
        Item,
        Wait,
        Person,
        Team,
        is_done,
        Milestone,
        duration,
        Task,
        lead_of,
        helpers_of,
        Approval,
        approver_of,
        new_project,
        add_person,
        add_team,
        add_task,
        add_approval,
        add_milestone,
        add_holiday,
        parse_day,
        items,
        kind_of,
        people,
        teams_of,
        teams,
        members_of,
        project,
        waits_of,
        waited_on_by,
        roles_of,
        remove_holiday,
        find_item,
        set_estimate,
        find_person,
        find_team,
        join_team,
        leave_team,
        mark_done,
        reopen,
        assign,
        unassign,
        remove_wait,
        clear_plan,
    }
    store ++> main { load_plan, save_plan }
}
