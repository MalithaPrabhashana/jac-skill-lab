graph layers {
    focus | svc | main | pages.index;
}

graph spaces {
    space desk: native { entry main; svc; }
    space site: browser { pages.index; }

    app focusdesk { run desk, site; }
}

graph import {
    focus ++> svc {
        Data,
        Snapshot,
        Settings,
        advance,
        add_task,
        rename_task,
        remove_task,
        start_focus,
        pause,
        resume,
        stop,
        snapshot_of,
        History,
        Session,
        SessionRow,
        TaskTotal,
        find_task,
    }
    focus ++> pages.index { Snapshot, Task, Timer, History, SessionRow, TaskTotal }
    svc ++> pages.index {
        snapshot,
        new_task,
        change_task_name,
        delete_task,
        begin,
        hold,
        carry_on,
        finish,
        dismiss,
        change_settings,
        get_history,
    }
}
