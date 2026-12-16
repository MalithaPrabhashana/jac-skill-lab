graph layers {
    main | report | store | schedule | chains | plan;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    plan ++> store {
        PlanError,
        Project,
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
        WaitsFor,
        as_date,
        check_name,
        project,
        people,
        teams,
        items,
        members,
        lead_of,
        helpers_of,
        approver_of,
        waits_for,
    }
    plan ++> chains { PlanError, Item, Milestone, WaitsFor, items, waits_for, owner_of, link_wait }
    plan ++> report {
        Item,
        Task,
        Approval,
        Person,
        Team,
        Link,
        lead_of,
        helpers_of,
        approver_of,
        items,
        people,
        teams,
        teams_of,
        members,
        waits_for,
        waited_by,
        roles_of,
        project,
    }
    plan ++> main {
        PlanError,
        Milestone,
        as_date,
        start_plan,
        add_person,
        add_team,
        add_task,
        add_approval,
        add_milestone,
        add_holiday,
        person,
        team,
        item,
        join,
        assign,
        mark_done,
        waited_by,
    }
    chains ++> report { Step, is_done, is_open, blocked_by, impact, ready, unowned }
    chains ++> main { is_done, add_wait, loops, loop_text }
    chains ++> schedule { loops, loop_text, is_open, is_done }
    plan ++> schedule { PlanError, Item, Milestone, WaitsFor, project, as_date, items, item }
    schedule ++> report { Schedule, schedule, what_if }
    include plan ++> chains { add_task, add_milestone, add_approval, add_person, assign, mark_done }
    include plan ++> schedule {
        start_plan,
        add_holiday,
        add_person,
        add_task,
        add_approval,
        add_milestone,
        link_wait,
        mark_done,
    }
    include plan ++> store { item }
    store ++> main { load, save, read_doc, problems, build }
    report ++> main {
        days,
        list_items,
        list_people,
        list_teams,
        show_item,
        show_person,
        show_team,
        show_blocked,
        show_impact,
        show_ready,
        show_unowned,
        show_schedule,
        show_what_if,
    }
}
