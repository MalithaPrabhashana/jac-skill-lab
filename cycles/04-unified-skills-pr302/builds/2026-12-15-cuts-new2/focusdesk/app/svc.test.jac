test "tasks are added, renamed and removed" {
    assert add_task("   ") != "";
    assert add_task("Alpha") == "";
    tasks = [t for t in live_tasks() if t.name == "Alpha"];
    assert len(tasks) == 1;
    id = jid(tasks[0]);
    assert rename_task(id, "Beta") == "";
    assert tasks[0].name == "Beta";
    assert remove_task(id) == "";
    assert find_task(id) is None;
    assert rename_task(id, "Gamma") != "";
}

test "a focus session that runs out is logged and a break follows" {
    assert save_settings(25, 5, True) == "";
    add_task("Writing");
    task = [t for t in live_tasks() if t.name == "Writing"][0];
    assert start_focus(jid(task)) == "";
    t = timer_node();
    assert t.phase == "focus" and t.length == 1500;
    start = t.started_at;
    events = settle(start + 1500.5);
    assert events == ["focus_done"];
    assert t.phase == "break" and t.length == 300;
    logged = [task ->:Logged:-> [?:Session]];
    assert len(logged) == 1 and logged[0].length == 1500 and logged[0].completed;
    assert logged[0].started_at == start;
    assert settle(start + 1500.0 + 300.5) == ["break_done"];
    assert t.phase == "idle";
    assert len([t ->:Runs:-> [?:Task]]) == 0;
}

test "time paused does not count" {
    add_task("Reading");
    task = [t for t in live_tasks() if t.name == "Reading"][0];
    stop();
    start_focus(jid(task));
    t = timer_node();
    t.elapsed_before = 100.0;
    t.resumed_at = 0.0;
    assert settle(t.started_at + 5000.0) == [];
    assert t.phase == "focus";
    assert elapsed_of(t, t.started_at + 5000.0) == 100.0;
    stop();
    logged = [task ->:Logged:-> [?:Session]];
    assert len(logged) == 1 and logged[0].length == 100 and not logged[0].completed;
}

test "a phase that ended long ago is settled without an alert" {
    add_task("Later");
    task = [t for t in live_tasks() if t.name == "Later"][0];
    stop();
    start_focus(jid(task));
    t = timer_node();
    assert settle(t.started_at + 86400.0) == [];
    assert t.phase == "idle";
    assert len([task ->:Logged:-> [?:Session]]) == 1;
}

test "settings are checked" {
    assert save_settings(0, 5, True) != "";
    assert save_settings(25, 61, True) != "";
    assert save_settings(50, 10, False) == "";
    s = settings_node();
    assert s.focus_minutes == 50 and s.break_minutes == 10 and not s.sound;
}

test "history lists today's sessions and a week of totals per task" {
    add_task("Hist A");
    add_task("Hist B");
    a = [t for t in live_tasks() if t.name == "Hist A"][0];
    b = [t for t in live_tasks() if t.name == "Hist B"][0];
    base = 1700000000.0;
    days = [base + i * 86400.0 for i in range(7)];
    log_session(a, days[6] + 3600.0, 1500, True);
    log_session(a, days[6] + 7200.0, 600, False);
    log_session(a, days[2] + 100.0, 1500, True);
    log_session(b, days[0] + 50.0, 900, True);
    log_session(b, days[0] - 50.0, 900, True);
    h = history(days);
    assert [s.task_name for s in h.today] == ["Hist A", "Hist A"];
    assert h.today_total == 2100;
    assert not h.today[1].completed;
    mine = [t for t in h.week if t.task_name.startswith("Hist")];
    assert [t.task_name for t in mine] == ["Hist A", "Hist B"];
    assert mine[0].seconds == 3600 and mine[0].days == [0, 0, 1500, 0, 0, 0, 2100];
    assert mine[1].seconds == 900 and mine[1].days[0] == 900;
    remove_task(jid(b));
    assert "Hist B" in [t.task_name for t in history(days).week];
    assert history([]).week_total == 0;
}
