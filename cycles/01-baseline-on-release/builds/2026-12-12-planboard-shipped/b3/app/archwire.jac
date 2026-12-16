graph layers {
    layer plan { model; }
    layer rules { edits | chains | schedule; }
    layer files { store; }
    layer screen { views | main; }

    layer proofs { tests.*; }
}

graph spaces {
    space cli: native { entry main; }

    app planboard { run cli; }
}

graph import {
    edge Edited: plan --> rules;
    edge Stored: plan --> files;
    edge Checked: rules --> files;
    edge Shown: plan --> screen;
    edge Asked: rules --> screen;
    edge Opened: files --> screen;
    edge Modelled: plan --> proofs;
    edge Ruled: rules --> proofs;
    edge Filed: files --> proofs;
    edge Driven: screen --> proofs;

    model ++> tests.samples { Plan, parse_day }
    model ++> tests.plan { Plan, PlanError }
    model ++> tests.chains { Item }
    model ++> tests.schedule { PlanError, parse_day }
    model ++> tests.loops { Item, PlanError, Waits }
    edits ++> tests.samples { add_milestone, add_task, new_plan, wait_for }
    edits ++> tests.plan {
        add_approval,
        add_milestone,
        add_person,
        add_task,
        add_team,
        assign,
        finish,
        join,
        wait_for,
    }
    edits ++> tests.chains {
        add_approval,
        add_milestone,
        add_person,
        add_task,
        assign,
        finish,
        wait_for,
    }
    edits ++> tests.schedule { add_holiday, add_milestone, add_task, finish, wait_for }
    edits ++> tests.loops { link, wait_for }
    chains ++> tests.chains { BlockedBy, Impact, Reached, Settle, Unowned, ready }
    chains ++> tests.loops { BlockedBy, Impact, Settle, Unowned, loops }
    schedule ++> tests.schedule { Schedule, schedule }
    store ++> tests.plan { load, save }
    store ++> tests.loops { inspect, load }
    main ++> tests.commands { planboard }
    tests.samples ++> tests.plan | tests.schedule | tests.loops | tests.chains { house }

    model ++> [
        edits {
            Approval,
            Approves,
            Helps,
            Holds,
            Item,
            Leads,
            Member,
            Milestone,
            OnItem,
            Person,
            Plan,
            PlanError,
            Task,
            Team,
            Waits,
            Work,
        },
        chains { Item, Milestone, Plan, Waits },
        store {
            Approval,
            Approves,
            Helps,
            Holds,
            Item,
            Leads,
            Member,
            Milestone,
            OnItem,
            Person,
            Plan,
            PlanError,
            Task,
            Team,
            Waits,
            Work,
            parse_day,
        },
        views { Item, Leads, Member, OnItem, Person, Plan, Task, Team, Waits },
        main { PlanError, parse_day },
    ]
    edits ++> store {
        add_holiday,
        approve,
        assign,
        check_estimate,
        check_name,
        check_wait,
        join,
        link,
    }
    edits ++> main {
        add_approval,
        add_holiday,
        add_milestone,
        add_person,
        add_task,
        add_team,
        assign,
        finish,
        join,
        new_plan,
        wait_for,
    }
    model ++> schedule { Item, Plan, PlanError, Waits }
    chains ++> schedule { Forward }
    schedule ++> main { schedule }
    schedule ++> views { Schedule }
    chains ++> store { Settle, loop_text, loops }
    chains ++> edits { closed_by, loop_text }
    chains ++> main { BlockedBy, Impact, Unowned, ready }
    chains ++> views { Reached }
    store ++> main { create, inspect, load, save }
    views ++> main {
        days_text,
        item_lines,
        item_row,
        reached_lines,
        schedule_lines,
        table,
        items_lines,
        people_lines,
        person_lines,
        team_lines,
        teams_lines,
    }
}
