graph layers {
    main | cli | commands | chains | schedule | workdays | store | model;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    cli ++> main { run }
    commands ++> cli {
        plural,
        add_person,
        add_team,
        join_team,
        add_task,
        add_approval,
        add_milestone,
        mark_done,
        list_items,
        list_people,
        list_teams,
        show_item,
        assign,
        wait_for,
        show_person,
        show_team,
        blocked_by,
        impact,
        ready,
        unowned,
        add_holiday,
        list_holidays,
        schedule,
        problems_of,
        check,
    }
    store ++> commands { Loaded }
    chains ++> schedule { loops, loop_text }
    workdays ++> commands { Calendar, calendar_of, shown }
    schedule ++> commands { Slot, timetable }
    model ++> schedule { Plan, Item, PlanError }
    store ++> cli { read_plan, write_plan }
    chains ++> commands {
        Step,
        blockers,
        dependents,
        nearest_unowned,
        ready_items,
        loop_through,
        loops,
        loop_text,
    }
    model ++> cli { Plan, PlanError, new_plan }
    model ++> commands { Plan, PlanError, Item, Task, Approval, Milestone }
    model ++> chains { Plan, Item, Milestone, by_name }
    model ++> store { Plan, PlanError, Item, Task, Approval, Milestone, new_plan }
}
