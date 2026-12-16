graph layers {
    main | commands | cmdline | schedule | chains | store | workdays | model;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    commands ++> main { run_cli }
    cmdline ++> commands { Args, parse_args, spec_named, main_help, command_help }
    chains ++> commands {
        Reached,
        loop_if_waits,
        loop_text,
        loop_problems,
        blocked_by,
        impact_of,
        ready_items,
        unowned_before,
    }
    store ++> commands { load_file, save_file, new_plan }
    workdays ++> commands { Calendar, parse_date, show_date, calendar_for }
    schedule ++> commands { Slot, build_timeline }
    chains ++> schedule { find_loops, loop_text }
    model ++> schedule {
        PlanError,
        Item,
        WaitsFor,
        all_items,
        is_done,
        duration_of,
        name_of_item,
        wait_target,
        wait_source,
    }
    workdays ++> store { parse_date }
    model ++> commands {
        PlanError,
        duration_of,
        UsageError,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        WaitsFor,
        Leads,
        Helps,
        Approves,
        MemberOf,
        project,
        all_items,
        all_people,
        all_teams,
        item_named,
        person_named,
        team_named,
        find_item,
        find_person,
        find_team,
        kind_of,
        lead_of,
        approver_of,
        helpers_of,
        teams_of,
        members_of,
        waits_out,
        waits_in,
        wait_source,
        wait_target,
        is_done,
    }
    model ++> cmdline { UsageError }
    model ++> chains {
        Item,
        Milestone,
        WaitsFor,
        name_of_item,
        is_open,
        owner_of,
        all_items,
        is_done,
    }
    model ++> store {
        PlanError,
        Project,
        Item,
        Task,
        Approval,
        Milestone,
        Person,
        Team,
        WaitsFor,
        MemberOf,
        Leads,
        Helps,
        Approves,
        clear_plan,
        project,
        person_named,
        team_named,
        item_named,
        members_of,
        kind_of,
        lead_of,
        helpers_of,
        approver_of,
        wait_target,
    }
    include model ++> chains { Task, Approval, Person, Leads, clear_plan }
    include model ++> schedule { Project, Task, Approval, Milestone, clear_plan }
}
