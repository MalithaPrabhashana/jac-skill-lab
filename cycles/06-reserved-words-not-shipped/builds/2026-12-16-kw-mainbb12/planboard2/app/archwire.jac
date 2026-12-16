graph layers {
    main | commands | planfile | schedule | chains | model;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    model ++> main {
        PlanError,
        start_plan,
        add_person,
        add_team,
        add_task,
        add_approval,
        add_milestone,
        add_holiday,
        join_team,
        mark_done,
        clear_plan,
        Role,
        assign,
        unassign,
    }
    model ++> planfile {
        PlanError,
        Project,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        WaitsFor,
        Member,
        Works,
        Role,
        project,
        items,
        people,
        teams,
        members_of,
        kind_of,
        lead_of,
        staff_of,
        waits_of,
        wait_target,
    }
    model ++> commands {
        PlanError,
        Item,
        Task,
        Approval,
        Milestone,
        Role,
        project,
        items,
        people,
        teams,
        find_item,
        kind_of,
        days_of,
        status_of,
        lead_of,
        staff_of,
        teams_of,
        members_of,
        WaitsFor,
        Person,
        find_person,
        find_team,
        waits_of,
        waiters_of,
        wait_target,
        wait_source,
        work_of,
        work_item,
        is_done,
    }
    include model ++> chains {
        Person,
        Works,
        PlanError,
        Item,
        Task,
        Approval,
        Milestone,
        WaitsFor,
        Role,
        items,
        find_item,
        is_done,
        lead_of,
        staff_of,
        add_wait,
    }
    chains ++> main { wait_for, loop_problems }
    chains ++> schedule { find_loops, loop_text }
    include model ++> schedule {
        Project,
        Task,
        Approval,
        Milestone,
        PlanError,
        Item,
        WaitsFor,
        project,
        items,
        is_done,
        days_of,
        waits_of,
        waiters_of,
        wait_target,
        wait_source,
    }
    schedule ++> commands { Schedule, Slot, make_schedule }
    chains ++> commands { Reached, reach, ready_items, nearest_unowned, in_loop }
    planfile ++> main { load_plan, save_plan }
    commands ++> main {
        plural,
        list_items,
        list_people,
        list_teams,
        list_holidays,
        show_item,
        show_person,
        show_team,
        show_blocked_by,
        show_impact,
        show_unowned,
        show_ready,
        show_schedule,
        check_lines,
    }
}
