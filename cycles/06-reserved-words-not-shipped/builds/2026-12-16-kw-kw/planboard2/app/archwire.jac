graph layers {
    main | cli | schedule | chains | plan;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    plan ++> cli {
        PlanError,
        Loaded,
        Item,
        Task,
        Approval,
        load_plan,
        new_plan,
        save_plan,
        require_sound,
        items,
        people,
        teams,
        find_item,
        find_person,
        find_team,
        kind_of,
        is_done,
        lead_of,
        helpers_of,
        approver_of,
        waits_of,
        waiters_of,
        wait_target,
        wait_source,
        members_of,
        teams_of,
        add_person,
        add_team,
        join_team,
        add_task,
        add_approval,
        add_milestone,
        add_holiday,
        set_done,
        parse_date,
        assign,
        unassign,
        Project,
    }
    plan ++> chains {
        PlanError,
        Item,
        Milestone,
        Waits,
        items,
        find_item,
        is_done,
        owner_of,
        waits_of,
        wait_target,
    }
    chains ++> cli {
        Link,
        add_wait,
        remove_wait,
        blocked_by,
        impact,
        ready_items,
        first_unowned,
        find_loops,
        loop_text,
    }
    plan ++> schedule {
        PlanError,
        Project,
        Item,
        Task,
        Approval,
        items,
        is_done,
        parse_date,
        waits_of,
        waiters_of,
        wait_target,
        wait_source,
    }
    chains ++> schedule { find_loops, loop_text }
    schedule ++> cli { Calendar, Schedule, calendar_of, make_schedule }
    include plan ++> chains {
        new_plan,
        add_person,
        add_task,
        add_approval,
        add_milestone,
        assign,
        set_done,
        parse_text,
    }
    include plan ++> schedule {
        Loaded,
        new_plan,
        add_person,
        add_task,
        add_approval,
        add_milestone,
        set_done,
        parse_text,
        add_holiday,
    }
    include chains ++> schedule { add_wait }
    cli ++> main { run_command }
}
