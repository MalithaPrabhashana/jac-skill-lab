graph layers {
    layer model { plan | loops; }
    layer files { store; }
    layer answers { chains | schedule | workdays; }
    layer words { report; }
    layer command { cli | main; }
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    edge Stored: model --> files;
    edge Told: model --> answers;
    edge Planned: model --> command;
    edge Kept: files --> command;
    edge Said: model --> words;
    edge Worded: answers --> words;
    edge Shown: words --> command;

    plan ++> loops { Item, Plan, PlanError, Waits }
    plan ++> chains { Item, Plan, Task, Waits }
    plan ++> schedule { Item, Plan, PlanError, Waits }
    loops ++> schedule { loops_in }
    loops ++> store { loops_in }
    workdays ++> schedule { Calendar }
    schedule ++> report { Dated, schedule }
    chains ++> report { Link, blockers, impact, ready, unowned }
    plan ++> store {
        Approval,
        Approves,
        Item,
        Milestone,
        Person,
        Plan,
        PlanError,
        Role,
        Task,
        Team,
        Waits,
        join_team,
    }
    plan ++> report { Item, Milestone, Person, Plan, Role, Team, Waits }
    plan ++> cli { Approval, Milestone, Plan, PlanError, Role, Task, join_team }
    loops ++> cli { add_wait }
    store ++> cli { load_plan, problems_in, save_plan }
    report ++> cli {
        blockers_report,
        days,
        impact_report,
        item_report,
        items_report,
        people_report,
        person_report,
        ready_report,
        schedule_report,
        team_report,
        teams_report,
        unowned_report,
    }
    cli ++> main { run }
}
