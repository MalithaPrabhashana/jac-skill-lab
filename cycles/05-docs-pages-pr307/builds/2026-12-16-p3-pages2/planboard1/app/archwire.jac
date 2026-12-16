graph layers {
    main | views | schedule | chains | check | plan;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    plan ++> main {
        Plan,
        Item,
        PlanError,
        new_plan,
        parse_date,
        save_plan,
        add_person,
        add_team,
        add_task,
        add_approval,
        add_milestone,
        add_holiday,
        join_team,
        mark_done,
        read_raw,
        build_plan,
        assign,
        unassign,
        find_item,
        is_done,
    }
    plan ++> views {
        Plan,
        Item,
        Task,
        Approval,
        Milestone,
        Member,
        Leads,
        Helps,
        Approves,
        Waits,
        is_done,
        duration,
        kind_of,
        lead_of,
        helpers_of,
        items_of,
        people_of,
        teams_of,
        find_item,
        find_person,
        find_team,
    }
    chains ++> main {
        blocked_by,
        impact,
        ready,
        nearest_unowned,
        find_loops,
        loop_text,
        wait_for,
        path_between,
        Step,
    }
    check ++> main { raw_problems }
    plan ++> check { MOST_DAYS }
    chains ++> views { Step }
    chains ++> schedule { find_loops, loop_text }
    plan ++> schedule {
        Plan,
        Item,
        Waits,
        PlanError,
        parse_date,
        items_of,
        is_done,
        prereqs,
        dependents,
        duration,
    }
    schedule ++> main { schedule_plan }
    schedule ++> views { Schedule, critical, start_date, finish_date, end_date }
    plan ++> chains {
        Plan,
        PlanError,
        Item,
        Milestone,
        Waits,
        is_done,
        lead_of,
        items_of,
        prereqs,
        find_item,
        add_wait,
    }
    views ++> main {
        plural,
        list_items,
        list_people,
        list_teams,
        show_item,
        show_person,
        show_team,
        step_lines,
        ready_lines,
        unowned_lines,
        schedule_lines,
        what_if_lines,
    }
    include plan ++> chains {
        new_plan,
        add_task,
        add_milestone,
        add_approval,
        add_person,
        assign,
        mark_done,
        build_plan,
    }
    include plan ++> schedule {
        new_plan,
        add_task,
        add_person,
        add_approval,
        add_milestone,
        add_wait,
        add_holiday,
        mark_done,
        build_plan,
    }
}
