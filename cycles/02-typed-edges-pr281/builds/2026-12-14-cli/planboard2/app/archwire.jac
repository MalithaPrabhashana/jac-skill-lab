graph layers {
    main | plan | chains | schedule;

    """The tests: the plan and its file, the chain questions, the schedule, and the command line."""
    layer checks { tests.*; }
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    """The tests read the program; the program never reads the tests."""
    edge Tested: main | plan | chains | schedule --> checks;

    plan ++> tests.plan_test {
        PlanError,
        kind_of,
        all_items,
        item_named,
        person_named,
        team_named,
        is_done,
        people_on,
        lead_of,
        waits_on,
        waited_by,
        teams_of,
        members_of,
        start_plan,
        add_person,
        add_team,
        join_team,
        add_task,
        add_approval,
        add_milestone,
        add_holiday,
        mark_done,
        assign,
        unassign,
        add_wait,
        load_plan,
        plan_to_data,
        save_plan,
    }

    plan ++> tests.chains_test {
        WaitsFor,
        item_named,
        is_done,
        start_plan,
        add_person,
        add_task,
        add_approval,
        add_milestone,
        add_wait,
        assign,
        unassign,
        mark_done,
    }

    chains ++> tests.chains_test {
        blocked_by,
        impact,
        ready,
        unowned,
        loop_through,
        would_loop,
        find_loops,
        loop_text,
    }

    plan ++> tests.schedule_test {
        PlanError,
        WaitsFor,
        item_named,
        start_plan,
        add_person,
        add_task,
        add_approval,
        add_milestone,
        add_holiday,
        add_wait,
        mark_done,
    }

    schedule ++> tests.schedule_test { Calendar, plan_schedule }

    main ++> tests.cli_test { run }

    plan ++> chains { Item, Milestone, WaitsFor, all_items, item_named, is_done, owner_of }

    plan ++> schedule {
        PlanError,
        Item,
        Task,
        Approval,
        WaitsFor,
        project,
        all_items,
        parse_date,
        is_done,
    }

    chains ++> schedule { find_loops, loop_text }

    schedule ++> main { Schedule, plan_schedule, length_of_item }

    chains ++> main {
        blocked_by,
        impact,
        ready,
        unowned,
        loop_through,
        loop_text,
        would_loop,
        find_loops,
    }

    plan ++> main {
        PlanError,
        Item,
        Task,
        Approval,
        Person,
        Team,
        WaitsFor,
        kind_of,
        project,
        all_items,
        all_people,
        all_teams,
        item_named,
        person_named,
        team_named,
        parse_date,
        is_done,
        people_on,
        lead_of,
        waits_on,
        waited_by,
        teams_of,
        members_of,
        roles_of,
        start_plan,
        add_person,
        add_team,
        join_team,
        add_task,
        add_approval,
        add_milestone,
        add_holiday,
        mark_done,
        read_plan,
        load_plan,
        assign,
        unassign,
        add_wait,
        remove_wait,
        save_plan,
    }
}
