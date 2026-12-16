graph layers {
    main | commands | schedule | chains | store | model;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    model ++> main { PlanError, UsageError }
    model ++> store {
        PlanError,
        Plan,
        Person,
        Team,
        Item,
        Task,
        Approval,
        Milestone,
        Member,
        Leads,
        Helps,
        Approves,
        Waits,
        the_plan,
        items,
        people,
        teams,
        team_named,
        lead_of,
        helpers_of,
        approver_of,
        wait_on,
        waits_for,
    }
    model ++> commands {
        PlanError,
        UsageError,
        Person,
        Team,
        Item,
        Task,
        Approval,
        Milestone,
        Member,
        Approves,
        the_plan,
        items,
        people,
        teams,
        item_named,
        person_named,
        team_named,
        find_item,
        find_person,
        find_team,
        owner_of,
        is_done,
        is_open,
        Waits,
        Leads,
        Helps,
        lead_of,
        helpers_of,
        approver_of,
        wait_on,
        waits_for,
        waited_by,
    }
    store ++> main { load_plan, save_plan }
    store ++> commands { new_plan, read_doc, doc_problems, build }
    commands ++> main {
        cmd_init,
        cmd_add_person,
        cmd_add_team,
        cmd_join,
        cmd_add_task,
        cmd_add_approval,
        cmd_add_milestone,
        cmd_done,
        cmd_holiday,
        cmd_items,
        cmd_people,
        cmd_teams,
        cmd_show,
        cmd_assign,
        cmd_wait,
        cmd_person,
        cmd_team,
        cmd_blocked_by,
        cmd_impact,
        cmd_ready,
        cmd_unowned,
        cmd_schedule,
        plan_findings,
    }
    schedule ++> commands { Schedule, build_schedule, day_text }
    chains ++> schedule { find_loops, loop_text }
    model ++> schedule { PlanError, Item, the_plan, items, waits_for, waited_by, wait_on, is_done }
    chains ++> commands {
        blocked_by,
        impact_of,
        nearest_unowned,
        ready_items,
        loop_through,
        loop_text,
        find_loops,
    }
    model ++> chains { Item, Milestone, items, waits_for, waited_by, is_done, is_open, owner_of }
    include store ++> chains { build }
    include model ++> chains { find_item, find_person, Leads, Waits }
    include store ++> schedule { build }
    include model ++> schedule { find_item, Waits }
    include store ++> commands { write_doc }
}
