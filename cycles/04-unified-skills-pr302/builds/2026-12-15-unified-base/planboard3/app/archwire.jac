graph layers {
    main | plan | chains | schedule;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    plan ++> main {
        PlanError,
        Item,
        Task,
        Approval,
        Milestone,
        WaitsFor,
        Leads,
        is_date,
        kind_of,
        items,
        people,
        teams,
        item,
        person,
        team,
        waits_of,
        waiters_of,
        wait_target,
        wait_source,
        lead_of,
        helpers_of,
        approvers_of,
        project,
        members_of,
        teams_of,
        done_map,
        new_plan,
        names_text,
        open_plan,
        load_text,
        read_text,
        save_plan,
        add_person,
        add_team,
        join_team,
        leave_team,
        add_item,
        add_holiday,
        set_done,
        assign,
        unassign,
        add_wait,
        remove_wait,
    }
    plan ++> chains {
        Item,
        Milestone,
        WaitsFor,
        item,
        items,
        owner_of,
        done_map,
        waits_of,
        wait_target,
    }
    chains ++> main { Step, blocked_by, impact, ready, unowned }
    plan ++> schedule {
        PlanError,
        Item,
        Task,
        Approval,
        project,
        items,
        done_map,
        waits_of,
        wait_target,
        loops_in,
        loop_text,
    }
    schedule ++> main { Schedule, make_schedule }
}
