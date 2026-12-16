graph layers {
    layer core { model; }
    layer questions { chains | schedule; }
    layer keeping { edit | store; }
    layer screen { views | cli | main; }
    layer proof { tests.*; }
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    edge Asked: core --> questions;
    edge Kept: core --> keeping;
    edge Shown: core --> screen;
    edge Settled: questions --> keeping;
    edge Answered: questions --> screen;
    edge Used: keeping --> screen;
    edge Modelled: core --> proof;
    edge Questioned: questions --> proof;
    edge Edited: keeping --> proof;
    edge Driven: screen --> proof;

    model ++> chains { Plan, Item, Task, Milestone, Waits, Leads }
    model ++> edit {
        Plan,
        Person,
        Team,
        Item,
        Task,
        Approval,
        Milestone,
        Approves,
        HasItem,
        HasPerson,
        HasTeam,
        Member,
        PlanError,
        Leads,
        Helps,
        Waits,
    }
    model ++> store {
        Plan,
        Person,
        Team,
        Item,
        Task,
        Approval,
        Milestone,
        Approves,
        HasItem,
        HasPerson,
        HasTeam,
        Member,
        PlanError,
        Leads,
        Helps,
        Waits,
    }
    model ++> views {
        Plan,
        Person,
        Team,
        Item,
        Task,
        Approval,
        Milestone,
        Member,
        Approves,
        Leads,
        Helps,
        Waits,
    }
    model ++> cli { Plan, PlanError }
    chains ++> store { settle, find_loops, loop_text }
    chains ++> edit { loop_through, loop_text }
    chains ++> views { Step, blocked_by, impact, unowned, ready }
    model ++> schedule { Plan, Item, Waits, PlanError }
    chains ++> schedule { in_order }
    schedule ++> views { Schedule, make_schedule }
    chains ++> cli { settle }
    edit ++> cli {
        new_plan,
        add_person,
        add_team,
        join_team,
        add_task,
        add_approval,
        add_milestone,
        add_holiday,
        mark_done,
        assign,
        add_wait,
    }
    store ++> cli { load_plan, save_plan, read_day, most_days }
    views ++> cli {
        list_items,
        list_people,
        list_teams,
        list_holidays,
        show_item,
        show_person,
        show_team,
        show_blocked_by,
        show_impact,
        show_ready,
        show_unowned,
        show_schedule,
        show_what_if,
    }
    cli ++> main { run }
    model ++> tests.sketch { Plan, Item, Waits }
    edit ++> tests.sketch { new_plan, add_person, add_task, add_approval, add_milestone, assign }
    chains ++> tests.sketch { Step, settle }
    tests.sketch ++> tests.chains_test { sketch, finish_items, steps, names }
    chains ++> tests.chains_test {
        blocked_by,
        impact,
        unowned,
        ready,
        loop_through,
        loop_text,
        find_loops,
        in_order,
        BlockedBy,
        Impact,
        Unowned,
    }
    tests.sketch ++> tests.schedule_test { sketch, finish_items }
    model ++> tests.schedule_test { PlanError }
    schedule ++> tests.schedule_test { Schedule, make_schedule }
    store ++> tests.store_test { read_plan, write_plan }
    cli ++> tests.cli_test { run }
}
