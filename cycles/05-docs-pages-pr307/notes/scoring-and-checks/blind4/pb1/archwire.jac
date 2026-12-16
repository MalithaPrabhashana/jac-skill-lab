graph layers {
    main | plan | chains | sched | check;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    plan ++> main {
        Item,
        Plan,
        read_plan_file,
        build_plan,
        Task,
        Approval,
        PlanError,
        parse_date,
        save_plan,
        new_plan,
        all_items,
        all_people,
        all_teams,
        item_named,
        person_named,
        team_named,
        lead_of,
        approver_of,
        is_done,
        add_person,
        add_team,
        join_team,
        add_task,
        add_approval,
        add_milestone,
        mark_done,
        add_holiday,
        Member,
        Leads,
        Helps,
        Approves,
        WaitsFor,
        helpers_of,
        waits_of,
        waiters_of,
        assign,
        add_wait,
        is_open,
    }
    plan ++> chains { Item, Milestone, WaitsFor, is_open, is_done, owner_of, all_items }
    include plan ++> chains {
        Item,
        new_plan,
        add_person,
        add_task,
        add_approval,
        add_milestone,
        add_wait,
        mark_done,
        assign,
        find_person,
    }
    chains ++> main {
        loop_if_waits,
        loop_text,
        Reach,
        blocked_by,
        impact,
        first_unowned,
        ready_items,
    }
    plan ++> sched { Item, Plan, PlanError, parse_date, all_items, is_done, waits_of, waiters_of }
    chains ++> sched { find_loops, loop_text }
    include plan ++> sched {
        new_plan,
        add_person,
        add_task,
        add_approval,
        add_milestone,
        add_wait,
        item_named,
        mark_done,
        add_holiday,
        find_person,
    }
    plan ++> check { PlanError, parse_date, text_of, int_of, list_of, build_plan }
    chains ++> check { find_loops, loop_text }
    check ++> main { plan_problems }
    sched ++> main { Schedule, schedule_plan }
}
