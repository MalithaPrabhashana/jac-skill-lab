graph layers {
    main | parser | reports | commands | schedule | chains | calendar | store | model;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    model ++> store {
        PlanError,
        Plan,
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
        Waits,
        the_plan,
        all_items,
        all_people,
        all_teams,
        find_item,
        find_person,
        find_team,
        members_of,
        lead_of,
        helpers_of,
        approver_of,
        waits_for,
        clear_plan,
    }
    model ++> commands {
        PlanError,
        Person,
        Team,
        Item,
        Task,
        Approval,
        Milestone,
        Member,
        Approves,
        the_plan,
        all_items,
        all_people,
        all_teams,
        find_item,
        find_person,
        find_team,
        need_item,
        need_person,
        need_team,
        next_seq,
        members_of,
        teams_of,
        lead_of,
        helpers_of,
        approver_of,
        is_done,
        Link,
        Leads,
        Helps,
        Waits,
        waits_for,
        waited_on_by,
    }
    model ++> main { PlanError, UsageError }
    store ++> commands { Problem, new_plan, save_plan }
    store ++> main { load_plan, save_plan }
    commands ++> main {
        Session,
        cmd_init,
        cmd_info,
        cmd_add_person,
        cmd_add_team,
        cmd_join,
        cmd_leave,
        cmd_add_task,
        cmd_add_approval,
        cmd_add_milestone,
        cmd_done,
        cmd_reopen,
        cmd_items,
        cmd_people,
        cmd_teams,
        cmd_show,
        cmd_assign,
        cmd_unassign,
        cmd_approver,
        cmd_wait,
        cmd_unwait,
        cmd_person,
        cmd_team,
    }
    parser ++> main { build_parser }
    model ++> chains { Item, Milestone, all_items, waits_for, waited_on_by, is_done, has_owner }
    model ++> reports { Item, Approval, PlanError, the_plan, need_item, all_items, is_done }
    chains ++> reports {
        Step,
        blocked_by,
        impact,
        ready,
        unowned,
        loop_through,
        loop_text,
        find_loops,
    }
    commands ++> reports { Session, table, state_of, length_of, people_on }
    reports ++> main { cmd_blocked_by, cmd_impact, cmd_ready, cmd_unowned, cmd_schedule, cmd_check }
    chains ++> main { find_loops }
    include model ++> chains { Task, Approval, Person, Leads, Approves, Waits }
    include model ++> schedule { Task, Approval, Milestone, Waits }
    chains ++> commands { wait_would_loop, loop_text }
    commands ++> main { cmd_add_holiday, cmd_remove_holiday }
    model ++> schedule { Item, Link, PlanError, all_items, is_done, waits_for, waited_on_by }
    chains ++> schedule { find_loops, loop_text }
    schedule ++> reports { Slot, Schedule, plan_schedule }
    calendar ++> reports { WorkCalendar, make_calendar, show_date }
}
