graph layers {
    main | cli | checks | views | edit | schedule | chains | workdays | store | model;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    model ++> chains {
        Item,
        Task,
        Approval,
        Milestone,
        WaitsFor,
        all_items,
        is_done,
        lead_of,
        approver_of,
        prereqs,
    }
    chains ++> edit { loop_through }
    chains ++> schedule { find_loop }
    chains ++> checks { all_loops }
    model ++> checks { Item, Task, Approval, Milestone, Leads, Helps, Approves, all_items }
    checks ++> cli { plan_problems, check_report }
    model ++> schedule {
        PlanError,
        Item,
        all_items,
        is_done,
        prereqs,
        dependents,
        waits_of,
        waited_by,
    }
    workdays ++> views { calendar_from, show_day }
    schedule ++> views { plan_schedule }
    chains ++> views { Step, blocked_by, impact, ready, unowned }
    model ++> store {
        PlanError,
        Project,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        Member,
        Leads,
        Helps,
        Approves,
        WaitsFor,
        clear_plan,
        project,
        valid_name,
        kind_of_name,
        find_item,
        find_person,
        all_items,
        all_people,
        all_teams,
        helpers_of,
        approver_of,
        waits_of,
        members_of,
    }
    model ++> edit {
        PlanError,
        UsageError,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        Member,
        Leads,
        Helps,
        Approves,
        WaitsFor,
        project,
        valid_name,
        lead_of,
        approver_of,
        kind_of_name,
        person_named,
        team_named,
        item_named,
        days,
    }
    model ++> views {
        PlanError,
        prereqs,
        dependents,
        item_named,
        Item,
        Task,
        Approval,
        Person,
        Team,
        Wait,
        Leads,
        Helps,
        Approves,
        project,
        find_item,
        find_person,
        find_team,
        all_items,
        all_people,
        all_teams,
        is_done,
        lead_of,
        helpers_of,
        approver_of,
        waits_of,
        waited_by,
        teams_of,
        members_of,
        days,
    }
    model ++> cli { PlanError, UsageError }
    store ++> cli { parse_day, create_plan, load_plan, save_plan }
    edit ++> cli {
        assign,
        unassign,
        add_wait,
        remove_wait,
        add_person,
        add_team,
        join_team,
        leave_team,
        add_task,
        add_approval,
        add_milestone,
        add_holiday,
        mark_done,
        reopen,
    }
    views ++> cli {
        show_schedule,
        show_blocked_by,
        show_impact,
        show_ready,
        show_unowned,
        list_items,
        list_people,
        list_teams,
        list_holidays,
        show,
        summary,
    }
    cli ++> main { run }
}
