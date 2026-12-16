test "history lists today's sessions and totals each task over the last 7 days" {
    d = Data();
    add_task(d, "Write");
    add_task(d, "Read");
    w = d.tasks[0];
    r = d.tasks[1];
    now = datetime(2026, 12, 15, 18, 0).timestamp();
    def at(days_ago: int, hour: int) -> float {
        return (datetime(2026, 12, 15, hour, 0) - timedelta(days=days_ago)).timestamp();
    }
    d.sessions = [
        Session(
            id="a", task_id=w.id, task_name="Write", start=at(0, 9), seconds=1500, completed=True
        ),
        Session(
            id="b", task_id=r.id, task_name="Read", start=at(0, 11), seconds=600, completed=False
        ),
        Session(
            id="c", task_id=w.id, task_name="Write", start=at(2, 10), seconds=1500, completed=True
        ),
        Session(
            id="d", task_id=r.id, task_name="Read", start=at(6, 10), seconds=1500, completed=True
        ),
        Session(
            id="e", task_id=r.id, task_name="Read", start=at(7, 10), seconds=1500, completed=True
        ),
        Session(
            id="f", task_id="gone", task_name="Old", start=at(1, 10), seconds=900, completed=True
        ),
    ];
    h = history_of(d, now);
    assert [x.start_label for x in h.today] == ["09:00", "11:00"];
    assert h.today[1].task_name == "Read" and not h.today[1].completed;
    assert h.today_total == 2100;
    assert h.days[6] == "Today" and len(h.days) == 7;
    assert [t.task_name for t in h.totals] == ["Write", "Read", "Old (removed)"];
    assert h.totals[0].total == 3000
        and h.totals[0].per_day[6] == 1500
        and h.totals[0].per_day[4] == 1500;
    assert h.totals[1].total == 2100 and h.totals[1].per_day[0] == 1500;
    assert h.week_total == 6000 and h.day_totals[5] == 900;
}

test "a renamed task shows its new name in the history" {
    d = Data();
    add_task(d, "Draft");
    tid = d.tasks[0].id;
    start_focus(d, tid, 1000.0);
    advance(d, 2500.0);
    rename_task(d, tid, "Final draft");
    h = history_of(d, 2600.0);
    assert h.totals[0].task_name == "Final draft";
}
