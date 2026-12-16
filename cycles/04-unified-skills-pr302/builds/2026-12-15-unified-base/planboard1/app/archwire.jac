graph layers {
    """What planboard is: the command line and the plan it answers questions about."""
    layer program { main | cli | plan | chains | schedule | checks; }
    """The tests that neojac test runs, each over plans it builds itself."""
    layer suite { tests.*; }
}

graph spaces {
    space planboard: native { entry main; }

    app planboard { run planboard; }
}

graph import {
    edge Tested: program --> suite;

    cli ++> tests.command_tests { Outcome, execute }

    checks ++> tests.check_tests { check_plan, find_loops }

    plan ++> tests.chain_tests { Board, board_from_json }
    chains ++> tests.chain_tests {
        Reached,
        blocked_by,
        impact,
        ready,
        unowned,
        in_loop,
        loop_if_waits,
        loop_text,
    }
    plan ++> tests.schedule_tests { Board, PlanError, board_from_json }
    schedule ++> tests.schedule_tests { Calendar, Schedule, Slot, plan_schedule }
    checks ++> cli { check_file }
    chains ++> checks { loop_text }
    plan ++> checks { PlanError }
    schedule ++> cli { Schedule, plan_schedule }
    chains ++> schedule { loop_text }
    plan ++> schedule { Board, Item, WaitsFor, PlanError, sort_items, source_of }
    chains ++> cli {
        Reached,
        blocked_by,
        impact,
        ready,
        unowned,
        in_loop,
        loop_if_waits,
        loop_text,
    }
    plan ++> chains { Board, Item, Milestone, WaitsFor, sort_items }
    cli ++> main { execute }
    plan ++> cli {
        Board,
        Person,
        Team,
        WaitsFor,
        Leads,
        target_of,
        source_of,
        MemberOf,
        Approves,
        Item,
        Task,
        Approval,
        Milestone,
        PlanError,
        UsageError,
        check_name,
        parse_date,
        parse_days,
        new_board,
        load_board,
        save_board,
    }
}
