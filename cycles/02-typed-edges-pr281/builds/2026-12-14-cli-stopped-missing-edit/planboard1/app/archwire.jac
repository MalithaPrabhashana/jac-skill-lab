graph layers {
    main | plan;
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    plan ++> main {
        PlanError, Item, Task, Approval, Milestone, Person, Team,
        load, save, new_plan, plan_node, parse_date,
        all_items, all_people, all_teams, find_item, find_person, find_team,
        is_done, lead_of, helpers_of, approver_of, members_of, teams_of,
        add_task, add_approval, add_milestone, add_person, add_team,
        join_team, leave_team, mark_done
    }
}
