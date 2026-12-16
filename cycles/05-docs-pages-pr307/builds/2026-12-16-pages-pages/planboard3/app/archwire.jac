graph layers {
    main | cli | schedule | chains | store | model;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    model ++> store {
        PlanError,
        Project,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        Works,
        Approves,
        Member,
        Waits,
        find_person,
        find_item,
        kind_of,
        lead_of,
        helpers_of,
        approver_of,
        project,
        all_teams,
        all_items,
        all_people,
        waits_for,
    }
    model ++> chains { Item, Waits, is_done, has_owner, all_items }
    model ++> cli {
        PlanError,
        UsageError,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        Works,
        Approves,
        Member,
        Waits,
        kind_of,
        lead_of,
        helpers_of,
        approver_of,
        project,
        all_teams,
        all_items,
        all_people,
        find_item,
        find_person,
        find_team,
        item,
        person,
        team,
        name_taken,
        is_done,
        status_of,
        waits_for,
        waited_by,
    }
    store ++> cli { read_plan, save_plan, new_plan, clear_plan, valid_name, parse_date }
    chains ++> cli {
        Step,
        loop_if_waits,
        loop_through,
        find_loops,
        upstream,
        downstream,
        ready_items,
        nearest_unowned,
    }
    schedule ++> cli { Timeline, timeline, parse_what_if }
    chains ++> schedule { loop_through }
    model ++> schedule {
        Item,
        Waits,
        PlanError,
        UsageError,
        project,
        all_items,
        is_done,
        duration,
        waits_for,
        waited_by,
    }
    include store ++> chains { build }
    include model ++> chains { item }
    include store ++> schedule { build }
    include model ++> schedule { item }
    cli ++> main { run }
}
