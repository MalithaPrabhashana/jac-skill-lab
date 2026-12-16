graph layers {
    main | cli | schedule | chains | store | model;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    cli ++> main { run }
    model ++> store {
        PlanError,
        Plan,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        Waits,
        Leads,
        Helps,
        Approves,
        Member,
    }
    model ++> chains { Item, Task, Approval, Milestone, Waits }
    include model ++> chains { Person, Leads }
    model ++> cli {
        PlanError,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        Waits,
        Leads,
        Helps,
        Approves,
        Member,
    }
    store ++> chains { is_done, lead_of, approver_of }
    store ++> cli {
        load,
        save,
        start_plan,
        the_plan,
        all_items,
        all_people,
        all_teams,
        find_item,
        find_person,
        find_team,
        item_named,
        person_named,
        team_named,
        lead_of,
        helpers_of,
        people_on,
        is_done,
        valid_date,
    }
    chains ++> cli {
        blocked_by,
        impact,
        ready_items,
        unowned,
        loop_if_waits,
        find_loops,
        loop_text,
    }
    chains ++> schedule { find_loops, loop_text }
    model ++> schedule { PlanError, Plan, Item, Task, Approval, Waits }
    include model ++> schedule { Milestone }
    store ++> schedule { is_done }
    schedule ++> cli { make_schedule, Schedule }
}
