graph layers {
    main | cli | checks | schedule | chains | store | plan;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    plan ++> store {
        Item,
        Plan,
        Person,
        Team,
        Task,
        Member,
        Leads,
        Helps,
        Approves,
        Approval,
        Milestone,
        PlanError,
        members_of,
        waits_of,
        link_wait,
    }
    plan ++> cli {
        Plan,
        Item,
        Task,
        Approval,
        Wait,
        PlanError,
        is_done,
        teams_of,
        members_of,
        items_led,
        waits_of,
        waits_on,
        unlink_wait,
    }
    store ++> cli { new_plan, parse_day, read_doc, build, save }
    plan ++> chains { Plan, Item, Task, Approval, PlanError, is_done, wait_edge, link_wait }
    chains ++> cli { blocked_by, impact, ready, unowned, add_wait }
    plan ++> schedule { Plan, Item, Task, Approval, PlanError, is_done, waits_of, waits_on }
    store ++> schedule { parse_day }
    chains ++> schedule { find_loops, loop_text }
    include chains ++> schedule { add_wait }
    include plan ++> schedule { link_wait }
    schedule ++> cli { Schedule, Slot, make_schedule, day_text }
    store ++> checks { parse_day, build, text_of, list_of, count_of }
    chains ++> checks { find_loops, loop_text }
    checks ++> cli { problems }
    cli ++> main { run }
}
