impl page -> JsxPage {
    has snap: Snapshot = Snapshot();
    has offset: float = 0.0;
    has clock: float = 0.0;
    has view: str = "timer";
    has picked: str = "";
    has alert: str = "";
    has alert_kind: str = "";
    has error: str = "";
    has busy: Ref[bool] = Ref(False);
    has ticker: Ref[any] = Ref(None);
    has synced: Ref[float] = Ref(0.0);

    async def refresh {
        if busy.current {
            return;
        }
        busy.current = True;
        try {
            got = await snapshot(today_start());
            snap = got;
            offset = got.now - now_seconds();
            clock = now_seconds();
            synced.current = clock;
            if got.timer.phase == "focus"
                or picked == ""
                or picked not in [t.id for t in got.tasks]
            {
                picked = got.timer.task_id
                    if got.timer.task_id != ""
                    else (got.tasks[0].id if len(got.tasks) > 0 else "");
            }
            for ev in got.events {
                announce(ev, got);
            }
        } except Exception as ex {
            error = "Could not reach Focusdesk's data: " + str(ex);
        }
        busy.current = False;
    }

    def announce(ev: str, got: Snapshot) {
        alert_kind = ev;
        if ev == "focus_done" {
            alert = "Focus session done. Take a "
                + str(got.settings.break_minutes)
                + " minute break.";
        } else {
            alert = "Break is over. Ready for the next focus session?";
        }
        document.title = "⏰ "
            + ("Break time" if ev == "focus_done" else "Back to focus")
            + " · Focusdesk";
        if got.settings.sound {
            chime(ev);
        }
    }

    def remaining_now -> float {
        t = snap.timer;
        if t.phase == "idle" {
            return 0.0;
        }
        extra = max(0.0, clock + offset - snap.now) if t.running else 0.0;
        return float(t.length) - (t.elapsed + extra);
    }

    def on_tick {
        clock = now_seconds();
        t = snap.timer;
        due = t.phase != "idle" and t.running and remaining_now() <= 0.0;
        if due or clock - (synced.current or 0.0) > 10.0 {
            asyncio.create_task(refresh());
        }
    }

    def dismiss {
        alert = "";
        document.title = "Focusdesk";
    }

    def show_error(msg: str) {
        error = msg;
    }

    def pick(id: str) {
        picked = id;
        error = "";
    }

    async def act(problem: str) {
        error = problem;
        await refresh();
    }

    async def start {
        unlock_audio();
        dismiss();
        await act(await start_focus(picked));
    }

    async def do_pause {
        await act(await pause());
    }

    async def do_resume {
        unlock_audio();
        await act(await resume());
    }

    async def do_stop {
        dismiss();
        await act(await stop());
    }

    async can with entry {
        document.addEventListener("pointerdown", lambda { unlock_audio(); });
        window.addEventListener("focus", lambda { asyncio.create_task(refresh()); });
        ticker.current = setInterval(lambda { on_tick(); }, 250);
        await refresh();
    }

    can with exit {
        clearInterval(ticker.current);
    }

    remaining = (
        float(snap.timer.length)
        - (
            snap.timer.elapsed
            + (max(0.0, clock + offset - snap.now) if snap.timer.running else 0.0)
        )
    )
        if snap.timer.phase != "idle"
        else 0.0;
    picked_names = [t.name for t in snap.tasks if t.id == picked];
    picked_name = picked_names[0] if len(picked_names) > 0 else "";
    status = ""
        if snap.timer.phase == "idle"
        else (("Focus " if snap.timer.phase == "focus" else "Break ") + clock_text(remaining));

    return <div class="app">
        <header class="bar">
            <div class="brand"><span class="logo"></span>Focusdesk</div>
            <nav class="tabs">
                <button
                    type="button"
                    id="tab-timer"
                    class={"tab" + (" on" if view == "timer" else "")}
                    onClick={lambda { view = "timer"; }}
                >Timer</button>
                <button
                    type="button"
                    id="tab-history"
                    class={"tab" + (" on" if view == "history" else "")}
                    onClick={lambda { view = "history"; }}
                >History</button>
                <button
                    type="button"
                    id="tab-settings"
                    class={"tab" + (" on" if view == "settings" else "")}
                    onClick={lambda { view = "settings"; }}
                >Settings</button>
            </nav>
            <div class="status">{status}</div>
        </header>
        {<div class={"alert " + alert_kind} role="alert" id="alert">
            <span class="bell"></span>
            <span class="msg">{alert}</span>
            <button type="button" class="small" onClick={dismiss}>OK</button>
        </div>
            if alert != ""
            else None}
        {<div class="error" role="status">
            <span class="msg">{error}</span>
            <button
                type="button"
                class="small ghost"
                onClick={lambda { error = ""; }}
            >Dismiss</button>
        </div>
            if error != ""
            else None}
        <main class="content">
            {<div class="split">
                <TaskList
                    tasks={snap.tasks}
                    selected={picked}
                    active={snap.timer.task_id}
                    on_pick={pick}
                    on_change={refresh}
                    on_error={show_error}
                />
                <TimerPanel
                    timer={snap.timer}
                    remaining={remaining}
                    settings={snap.settings}
                    picked_name={picked_name}
                    on_start={start}
                    on_pause={do_pause}
                    on_resume={do_resume}
                    on_stop={do_stop}
                />
            </div>
                if view == "timer"
                else (
                    <HistoryPanel />
                        if view == "history"
                        else <SettingsPanel settings={snap.settings} on_change={refresh} />
                )}
        </main>
    </div>;
}
