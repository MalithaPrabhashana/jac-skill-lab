graph layers {
    main | cli | views | schedule | chains | check | plan;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    plan ++> main {
        PlanError,
        read_raw,
        build_plan,
        write_plan,
        new_plan,
        add_person,
        add_team,
        person_named,
        team_named,
        join_team,
        add_task,
        add_approval,
        add_milestone,
        item_named,
        mark_done,
        assign,
        add_wait,
        add_holiday,
        is_done,
    }
    plan ++> views {
        Item,
        Person,
        Team,
        WaitsFor,
        Task,
        Approval,
        Milestone,
        is_done,
        duration_of,
        approver_of,
        lead_of,
        helpers_of,
        all_items,
        all_people,
        all_teams,
        kind_of,
        teams_of,
        members_of,
        waits_of,
        waiters_of,
        the_project,
    }
    cli ++> main { UsageError, make_parser, check_day, check_name, check_count }
    views ++> main {
        plural,
        list_items,
        list_people,
        list_teams,
        show_item,
        show_person,
        show_team,
        step_lines,
        ready_lines,
        unowned_line,
        schedule_lines,
        slip_lines,
    }
    plan ++> chains { Item, WaitsFor, Milestone, is_done, owner_of, all_items }
    chains ++> views { Step }
    chains ++> main { blocked_by, impact, ready_items, first_unowned, loop_if_waits, loop_text }
    check ++> main { check_plan }
    plan ++> schedule {
        PlanError,
        Item,
        Project,
        WaitsFor,
        the_project,
        all_items,
        is_done,
        duration_of,
        waits_of,
        waiters_of,
    }
    chains ++> schedule { find_loop, loop_text }
    schedule ++> views { Schedule, end_date, start_date, finish_date }
    schedule ++> main { plan_schedule }
    include plan ++> chains { build_plan, item_named }
    include plan ++> schedule { build_plan }
}
