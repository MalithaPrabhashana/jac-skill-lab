test "tasks are added, renamed and removed" {
    d = Data();
    assert add_task(d, "  Write   report ");
    assert not add_task(d, "   ");
    assert len(d.tasks) == 1 and d.tasks[0].name == "Write report";
    tid = d.tasks[0].id;
    assert rename_task(d, tid, "Write the report");
    assert d.tasks[0].name == "Write the report";
    assert not rename_task(d, tid, "");
    assert not rename_task(d, "nope", "x");
    assert remove_task(d, tid, 0.0);
    assert len(d.tasks) == 0;
    assert not remove_task(d, tid, 0.0);
}

test "a focus session runs its length, records itself and starts the break" {
    d = Data();
    add_task(d, "Read");
    tid = d.tasks[0].id;
    assert start_focus(d, tid, 1000.0);
    assert d.timer.phase == "focus" and d.timer.planned == 1500;
    assert not advance(d, 1000.0 + 1499.0);
    assert advance(d, 1000.0 + 1500.0);
    assert d.timer.phase == "break" and d.timer.alert == "focus_done";
    assert len(d.sessions) == 1;
    s = d.sessions[0];
    assert s.task_id == tid and s.seconds == 1500 and s.completed and s.start == 1000.0;
    assert d.timer.ends_at == 1000.0 + 1500.0 + 300.0;
    assert advance(d, 1000.0 + 1800.0);
    assert d.timer.phase == "idle" and d.timer.alert == "break_done";
    assert d.timer.task_id == tid;
}

test "pausing holds the time left, and resuming carries on from it" {
    d = Data();
    add_task(d, "Code");
    start_focus(d, d.tasks[0].id, 0.0);
    assert pause(d, 600.0);
    assert d.timer.paused and d.timer.remaining == 900.0;
    assert not pause(d, 610.0);
    assert not advance(d, 5000.0);
    assert resume(d, 5000.0);
    assert d.timer.ends_at == 5900.0;
    assert not advance(d, 5899.0);
    assert advance(d, 5900.0);
    assert d.sessions[0].seconds == 1500;
}

test "stopping keeps what was focused, unless it was under a minute" {
    d = Data();
    add_task(d, "Plan");
    tid = d.tasks[0].id;
    start_focus(d, tid, 0.0);
    assert stop(d, 30.0);
    assert len(d.sessions) == 0 and d.timer.phase == "idle";
    start_focus(d, tid, 100.0);
    stop(d, 100.0 + 600.0);
    assert len(d.sessions) == 1;
    assert d.sessions[0].seconds == 600 and not d.sessions[0].completed;
    assert not stop(d, 800.0);
}

test "settings set the lengths of the next sessions" {
    d = Data();
    d.settings = Settings(focus_minutes=50, break_minutes=10, sound=False);
    add_task(d, "Deep work");
    start_focus(d, d.tasks[0].id, 0.0);
    assert d.timer.planned == 3000;
    advance(d, 3000.0);
    assert d.timer.planned == 600 and d.timer.ends_at == 3600.0;
}

test "a session that ended while the app was closed is kept" {
    d = Data();
    add_task(d, "Write");
    start_focus(d, d.tasks[0].id, 0.0);
    assert advance(d, 100000.0);
    assert len(d.sessions) == 1 and d.sessions[0].completed;
    assert d.timer.phase == "idle" and d.timer.alert == "break_done";
}

test "removing the task being timed stops its session and keeps its history" {
    d = Data();
    add_task(d, "Email");
    tid = d.tasks[0].id;
    start_focus(d, tid, 0.0);
    remove_task(d, tid, 300.0);
    assert d.timer.phase == "idle";
    assert len(d.sessions) == 1 and d.sessions[0].task_name == "Email";
}
