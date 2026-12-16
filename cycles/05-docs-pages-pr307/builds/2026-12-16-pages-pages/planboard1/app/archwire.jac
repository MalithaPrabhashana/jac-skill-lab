graph layers {
    main | views | checks | schedule | workdays | chains | plan;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    plan ++> main {
        Project,
        PlanError,
        Person,
        Team,
        Milestone,
        Works,
        Member,
        APPROVER,
        load_plan,
        project,
        save_plan,
        check_name,
        find_person,
        find_team,
        find_item,
        person,
        team,
        item,
        members_of,
        all_items,
        all_people,
        all_teams,
        parse_day,
        new_plan,
        make_item,
        Waits,
        HELPER,
        LEAD,
        assign,
        unassign,
        add_wait,
        Approval,
        is_done,
        days_text,
    }
    plan ++> views {
        Item,
        Person,
        Team,
        Waits,
        Milestone,
        Task,
        Approval,
        is_done,
        owner_of,
        lead_of,
        people_in,
        HELPER,
        LEAD,
        teams_of,
        members_of,
        waits_on,
        waited_by,
        target_of,
        source_of,
        roles_of,
        days_text,
        project,
    }
    plan ++> chains { Item, Milestone, Waits, is_done, owner_of, all_items, waits_on, target_of }
    include plan ++> chains { new_plan, make_item, add_wait, assign, Person, LEAD }
    chains ++> main { blocked_by, impact, ready, unowned, loop_if_waits, loop_text }
    plan ++> checks { Item, Approval, Milestone, people_in, all_items, LEAD, HELPER, APPROVER }
    include plan ++> checks { new_plan, make_item, assign, add_wait, Person, Works, Waits }
    chains ++> checks { loops, loop_text }
    checks ++> main { rule_problems }
    include plan ++> main { lead_of }
    plan ++> schedule {
        Item,
        Project,
        PlanError,
        is_done,
        waits_on,
        waited_by,
        source_of,
        target_of,
        all_items,
        project,
        parse_day,
    }
    include plan ++> schedule { new_plan, make_item, add_wait, Waits }
    chains ++> schedule { loops, loop_text }
    workdays ++> schedule { Calendar }
    schedule ++> views { Schedule }
    schedule ++> main { make_schedule }
    views ++> main {
        item_lines,
        people_lines,
        team_lines,
        item_page,
        person_page,
        team_page,
        chain_lines,
        schedule_lines,
    }
}
