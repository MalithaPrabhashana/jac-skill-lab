graph layers {
    model | svc | web | ui.kit | ui.tasks | ui.timer | ui.history | ui.settings | pages.index;
}

graph spaces {
    space api: native { svc; }
    space site: browser { entry web; pages.* | ui.*; }

    app web { run api; serve site; }
    app focusdesk { run site, api; }
}

graph import {
    model ++> svc {
        Snapshot,
        TaskView,
        SettingsView,
        TimerView,
        SessionView,
        TaskTotal,
        HistoryView,
    }
    model ++> ui.tasks { TaskView }
    model ++> ui.timer { TimerView, SettingsView }
    model ++> ui.settings { SettingsView }
    model ++> ui.history { HistoryView }
    model ++> pages.index { Snapshot }
    svc ++> ui.tasks { add_task, rename_task, remove_task }
    svc ++> ui.settings { save_settings }
    svc ++> ui.history { history }
    svc ++> pages.index { snapshot, start_focus, pause, resume, stop }
    ui.kit ++> ui.tasks { span_text }
    ui.kit ++> ui.timer { clock_text }
    ui.kit ++> ui.settings { chime }
    ui.kit ++> ui.history { span_text, day_starts, time_of, weekday_of }
    ui.kit ++> pages.index { now_seconds, clock_text, today_start, unlock_audio, chime }
    ui.tasks ++> pages.index { TaskList }
    ui.timer ++> pages.index { TimerPanel }
    ui.settings ++> pages.index { SettingsPanel }
    ui.history ++> pages.index { HistoryPanel }
}
