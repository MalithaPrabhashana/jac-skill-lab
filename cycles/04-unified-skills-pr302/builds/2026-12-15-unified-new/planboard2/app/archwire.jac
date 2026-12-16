graph layers {
    main | cli | schedule | audit | chains | model;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    model ++> main {
        PlanError,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Waits,
        Member,
        is_finished,
        new_project,
        write_raw,
        to_raw,
        add_person,
        add_team,
        find_person,
        find_team,
        join_team,
        leave_team,
        add_task,
        add_approval,
        add_milestone,
        add_holiday,
        parse_day,
        find_item,
        mark_done,
        all_people,
        all_teams,
        all_items,
        owner_of,
        lead_of,
        approver_of,
        helpers_of,
        assign,
        unassign,
        open_roles,
        clear_plan,
        read_raw,
        build,
        project,
    }
    model ++> chains {
        forget_finished,
        PlanError,
        Item,
        Milestone,
        Waits,
        is_finished,
        owner_of,
        all_items,
    }
    chains ++> main { Link, blocked_by, impact, add_wait, remove_wait, ready_items, unowned }
    cli ++> main { build_parser }
    model ++> schedule {
        PlanError,
        Item,
        Project,
        Waits,
        project,
        all_items,
        is_finished,
        parse_day,
    }
    schedule ++> main { Timeline, plan_schedule }
    audit ++> main { audit_plan, blocking_problems }
}
