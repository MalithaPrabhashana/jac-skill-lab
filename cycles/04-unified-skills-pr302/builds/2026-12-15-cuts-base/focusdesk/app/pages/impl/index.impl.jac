impl clock(secs: float) -> str {
    s = int(math.ceil(max(0.0, secs)));
    return f"{s // 60:02d}:{s % 60:02d}";
}

impl span(secs: int) -> str {
    mins = int(round(float(secs) / 60.0));
    if mins < 60 {
        return f"{mins}m";
    }
    return f"{mins // 60}h {mins % 60:02d}m";
}

impl cell(secs: int) -> str {
    if secs <= 0 {
        return "–";
    }
    return span(secs);
}

impl bar_width(total: int, top: int) -> int {
    if top <= 0 {
        return 0;
    }
    return max(2, int(round(100.0 * float(total) / float(top))));
}

impl time_left(t: Timer, at: float) -> float {
    if t.phase == "idle" {
        return 0.0;
    }
    if t.paused {
        return t.remaining;
    }
    return max(0.0, t.ends_at - at);
}

impl page -> JsxPage {
    has snap: Snapshot | None = None;
    has offset: float = 0.0;
    has nowms: float = Date.now();
    has view: str = "timer";
    has draft: str = "";
    has editing: str = "";
    has edit_text: str = "";
    has removing: str = "";
    has chosen: str = "";
    has err: str = "";
    has asking: bool = False;
    has seen_alert: int = -1;
    has focus_input: str = "25";
    has break_input: str = "5";
    has sound_input: bool = True;
    has saved_note: str = "";
    has ticker: Ref[any] = Ref(None);
    has audio: Ref[any] = Ref(None);
    has hist: History | None = None;
    has hist_err: str = "";

    tasks: list[Task] = snap.tasks if snap is not None else [];
    timer: Timer | None = snap.timer if snap is not None else None;
    phase: str = timer.phase if timer is not None else "idle";
    paused: bool = timer.paused if timer is not None else False;
    left: float = time_left(timer, nowms / 1000.0 + offset) if timer is not None else 0.0;
    alert: str = timer.alert if timer is not None else "";
    current_task: str = timer.task_name if timer is not None else "";
    focus_len: int = snap.settings.focus_minutes if snap is not None else 25;
    break_len: int = snap.settings.break_minutes if snap is not None else 5;
    selected: str = chosen
        if chosen != ""
        else (
            timer.task_id
                if timer is not None and timer.task_id != ""
                else (tasks[0].id if len(tasks) > 0 else "")
        );
    shown: str = clock(left) if phase != "idle" else clock(float(focus_len * 60));
    today_rows: list[SessionRow] = hist.today if hist is not None else [];
    week_rows: list[TaskTotal] = hist.totals if hist is not None else [];
    day_labels: list[str] = hist.days if hist is not None else [];
    day_sums: list[int] = hist.day_totals if hist is not None else [];
    today_total: int = hist.today_total if hist is not None else 0;
    week_total: int = hist.week_total if hist is not None else 0;
    top_total: int = week_rows[0].total if len(week_rows) > 0 else 0;

    def unlock_audio {
        try {
            if audio.current is None {
                audio.current = new(AudioContext);
            }
            if audio.current.state == "suspended" {
                audio.current.resume();
            }
        } except Exception as e {
            audio.current = None;
        }
    }

    def chime {
        unlock_audio();
        ctx: any = audio.current;
        if ctx is None {
            return;
        }
        t0: float = ctx.currentTime;
        notes = [880.0, 660.0, 990.0];
        for (i, f) in enumerate(notes) {
            at = t0 + float(i) * 0.32;
            o: any = ctx.createOscillator();
            g: any = ctx.createGain();
            o.type = "sine";
            o.frequency.value = f;
            g.gain.setValueAtTime(0.0001, at);
            g.gain.exponentialRampToValueAtTime(0.35, at + 0.02);
            g.gain.exponentialRampToValueAtTime(0.0001, at + 0.3);
            o.connect(g);
            g.connect(ctx.destination);
            o.start(at);
            o.stop(at + 0.32);
        }
    }

    def take(s: Snapshot) {
        first = snap is None;
        offset = s.now - Date.now() / 1000.0;
        nowms = Date.now();
        snap = s;
        err = "";
        if first {
            focus_input = str(s.settings.focus_minutes);
            break_input = str(s.settings.break_minutes);
            sound_input = s.settings.sound;
        }
        if s.timer.alert != "" and s.timer.alert_id != seen_alert {
            if s.settings.sound {
                chime();
            }
        }
        if s.timer.alert_id != seen_alert and seen_alert >= 0 and view == "history" {
            asyncio.create_task(load_history());
        }
        seen_alert = s.timer.alert_id;
        if s.timer.phase == "idle" {
            document.title = "Focusdesk";
        }
    }

    async def load_history {
        try {
            h: History = await get_history();
            hist = h;
            hist_err = "";
        } except RemoteError as x {
            hist_err = f"Could not load the history: {x}";
        }
    }

    async def open_history {
        view = "history";
        await load_history();
    }

    async def refresh {
        if asking {
            return;
        }
        asking = True;
        try {
            take(await snapshot());
        } except RemoteError as e {
            err = f"Could not reach Focusdesk: {e}";
        }
        asking = False;
    }

    def tick {
        nowms = Date.now();
        if snap is None {
            return;
        }
        t = snap.timer;
        if t.phase != "idle" {
            rest = time_left(t, nowms / 1000.0 + offset);
            label = "Focus" if t.phase == "focus" else "Break";
            document.title = f"{clock(rest)} · {label} — Focusdesk";
            if not t.paused and rest <= 0.0 {
                asyncio.create_task(refresh());
            }
        }
    }

    can with entry {
        ticker.current = setInterval(tick, 250);
        asyncio.create_task(refresh());
    }

    can with exit {
        clearInterval(ticker.current);
    }

    async def add(e: any) {
        e.preventDefault();
        name = draft.strip();
        if name == "" {
            return;
        }
        draft = "";
        try {
            take(await new_task(name));
        } except RemoteError as x {
            err = str(x);
        }
    }

    def start_rename(t: Task) {
        editing = t.id;
        edit_text = t.name;
        removing = "";
    }

    async def save_rename(task_id: str) {
        name = edit_text.strip();
        editing = "";
        if name == "" {
            return;
        }
        try {
            take(await change_task_name(task_id, name));
        } except RemoteError as x {
            err = str(x);
        }
    }

    async def rename_key(e: any, task_id: str) {
        if e.key == "Enter" {
            e.preventDefault();
            await save_rename(task_id);
        } elif e.key == "Escape" {
            editing = "";
        }
    }

    async def remove(task_id: str) {
        removing = "";
        if chosen == task_id {
            chosen = "";
        }
        try {
            take(await delete_task(task_id));
        } except RemoteError as x {
            err = str(x);
        }
    }

    async def start(task_id: str) {
        unlock_audio();
        if task_id == "" {
            err = "Add a task first, then start a focus session for it.";
            return;
        }
        chosen = task_id;
        try {
            take(await begin(task_id));
        } except RemoteError as x {
            err = str(x);
        }
    }

    async def do_pause {
        try {
            take(await hold());
        } except RemoteError as x {
            err = str(x);
        }
    }

    async def do_resume {
        unlock_audio();
        try {
            take(await carry_on());
        } except RemoteError as x {
            err = str(x);
        }
    }

    async def do_stop {
        try {
            take(await finish());
        } except RemoteError as x {
            err = str(x);
        }
    }

    async def do_dismiss {
        try {
            take(await dismiss());
        } except RemoteError as x {
            err = str(x);
        }
    }

    async def next_session {
        await do_dismiss();
        await start(selected);
    }

    async def save_settings(e: any) {
        e.preventDefault();
        f = int(focus_input) if focus_input.strip().isdigit() else 0;
        b = int(break_input) if break_input.strip().isdigit() else 0;
        if f < 1 or f > 180 or b < 1 or b > 60 {
            saved_note = "Focus is 1 to 180 minutes, and a break 1 to 60.";
            return;
        }
        try {
            s: Snapshot = await change_settings(f, b, sound_input);
            take(s);
            focus_input = str(s.settings.focus_minutes);
            break_input = str(s.settings.break_minutes);
            sound_input = s.settings.sound;
            saved_note = "Saved. New lengths apply from the next session.";
        } except RemoteError as x {
            err = str(x);
        }
    }

    return <div class="app">
        <header class="bar">
            <span class="brand">Focusdesk</span>
            <nav class="tabs">
                <button
                    class={"tab on" if view == "timer" else "tab"}
                    onClick={lambda { view = "timer"; }}
                >Timer</button>
                <button
                    class={"tab on" if view == "history" else "tab"}
                    onClick={open_history}
                >History</button>
                <button
                    class={"tab on" if view == "settings" else "tab"}
                    onClick={lambda {
                        view = "settings";
                        saved_note = "";
                    }}
                >Settings</button>
            </nav>
        </header>
        {<div class="error" role="alert">{err} <button
                class="link"
                onClick={lambda { err = ""; }}
            >Dismiss</button></div>
            if err != ""
            else None}
        {<div class={"alert " + alert} role="alertdialog" aria-live="assertive">
            <div class="alert-text">
                <strong>
                    {"Focus session complete!" if alert == "focus_done" else "Break is over!"}
                </strong>
                <span>
                    {f"Nice work on {current_task}. Take a {break_len} minute break."
                        if alert == "focus_done"
                        else "Ready for the next focus session?"}
                </span>
            </div>
            <div class="alert-actions">
                {<button class="primary" onClick={next_session}>Start next session</button>
                    if alert == "break_done"
                    else None}
                <button onClick={do_dismiss}>{"OK" if alert == "focus_done" else "Not now"}</button>
            </div>
        </div>
            if alert != ""
            else None}
        {<section class="body" id="timer-view">
            <aside class="tasks">
                <h2>Tasks</h2>
                <form class="add" onSubmit={add}>
                    <input
                        id="new-task"
                        placeholder="New task"
                        maxlength="80"
                        value={draft}
                        onInput={lambda (e: any) { draft = e.target.value; }}
                    />
                    <button type="submit">Add</button>
                </form>
                {<p class="empty">No tasks yet. Add one to start focusing.</p>
                    if len(tasks) == 0
                    else None}
                <ul class="task-list">
                    {[
                        <li class={"task sel" if t.id == selected else "task"}>
                            {<div class="row">
                                <input
                                    class="rename"
                                    value={edit_text}
                                    aria-label="Task name"
                                    onInput={lambda (e: any) { edit_text = e.target.value; }}
                                    onKeyDown={lambda (e: any) { rename_key(e, t.id) }}
                                />
                                <button onClick={lambda { save_rename(t.id) }}>Save</button>
                                <button
                                    class="link"
                                    onClick={lambda { editing = ""; }}
                                >Cancel</button>
                            </div>
                                if editing == t.id
                                else (
                                    <div class="row">
                                        <span class="confirm">Remove “{t.name}”?</span>
                                        <button
                                            class="danger"
                                            onClick={lambda { remove(t.id) }}
                                        >Remove</button>
                                        <button
                                            class="link"
                                            onClick={lambda { removing = ""; }}
                                        >Keep</button>
                                    </div>
                                        if removing == t.id
                                        else <div class="row">
                                            <button
                                                class="name"
                                                title="Select this task"
                                                onClick={lambda { chosen = t.id; }}
                                            >{t.name}</button>
                                            <button
                                                class="icon"
                                                title="Start a focus session"
                                                aria-label={"Start " + t.name}
                                                onClick={lambda { start(t.id) }}
                                            >▶</button>
                                            <button
                                                class="icon"
                                                title="Rename"
                                                aria-label={"Rename " + t.name}
                                                onClick={lambda { start_rename(t); }}
                                            >✎</button>
                                            <button
                                                class="icon"
                                                title="Remove"
                                                aria-label={"Remove " + t.name}
                                                onClick={lambda {
                                                    removing = t.id;
                                                    editing = "";
                                                }}
                                            >✕</button>
                                        </div>
                                )}
                        </li>
                        for t in tasks
                    ]}
                </ul>
            </aside>
            <section class={"timer " + phase + (" paused" if paused else "")}>
                <div class="phase">
                    {("Paused · " if paused else "")
                        + (
                            "Focus"
                                if phase == "focus"
                                else ("Break" if phase == "break" else "Ready")
                        )}
                </div>
                <div class="clock" id="clock">{shown}</div>
                <div class="for">
                    {("on " + current_task)
                        if phase == "focus"
                        else (
                            "Rest your eyes, stretch, get some water."
                                if phase == "break"
                                else (f"{focus_len} minute focus, then a {break_len} minute break")
                        )}
                </div>
                <div class="controls">
                    {<button
                        class="primary big"
                        id="start"
                        disabled={len(tasks) == 0}
                        onClick={lambda { start(selected) }}
                    >Start focus</button>
                        if phase == "idle"
                        else None}
                    {<button class="big" id="pause" onClick={do_pause}>Pause</button>
                        if phase != "idle" and not paused
                        else None}
                    {<button class="primary big" id="resume" onClick={do_resume}>Resume</button>
                        if phase != "idle" and paused
                        else None}
                    {<button class="big" id="stop" onClick={do_stop}>
                        {"Stop" if phase == "focus" else "Skip break"}
                    </button>
                        if phase != "idle"
                        else None}
                </div>
                {<div class="hint">
                    {"Pick a task on the left, then start."
                        if len(tasks) > 0
                        else "Add a task on the left to begin."}
                </div>
                    if phase == "idle"
                    else None}
            </section>
        </section>
            if view == "timer"
            else None}
        {<section class="body single" id="settings-view">
            <form class="settings" onSubmit={save_settings}>
                <h2>Settings</h2>
                <label for="focus-min">Focus length (minutes)</label>
                <input
                    id="focus-min"
                    type="number"
                    min="1"
                    max="180"
                    value={focus_input}
                    onInput={lambda (e: any) { focus_input = e.target.value; }}
                />
                <label for="break-min">Break length (minutes)</label>
                <input
                    id="break-min"
                    type="number"
                    min="1"
                    max="60"
                    value={break_input}
                    onInput={lambda (e: any) { break_input = e.target.value; }}
                />
                <label class="check"><input
                        id="sound"
                        type="checkbox"
                        checked={sound_input}
                        onChange={lambda (e: any) { sound_input = e.target.checked; }}
                    /> Play a sound when a session or a break ends</label>
                <div class="controls left">
                    <button class="primary" type="submit">Save settings</button>
                    <button type="button" onClick={lambda { chime(); }}>Test sound</button>
                </div>
                {<p class="note">{saved_note}</p> if saved_note != "" else None}
            </form>
        </section>
            if view == "settings"
            else None}
        {<section class="body single" id="history-view">
            <div class="history">
                {<div class="error">{hist_err}</div> if hist_err != "" else None}
                <div class="card">
                    <div class="card-head">
                        <h2>Today</h2>
                        <span class="sum" id="today-total">{"Focused " + span(today_total)}</span>
                    </div>
                    {<p class="empty">No finished sessions today yet.</p>
                        if len(today_rows) == 0
                        else None}
                    {<table class="today">
                        <thead>
                            <tr><th>Started</th><th>Task</th><th class="num">Length</th></tr>
                        </thead>
                        <tbody>
                            {[
                                <tr>
                                    <td class="when">{r.start_label}</td>
                                    <td class="tname">
                                        {r.task_name}
                                        {<span class="badge">stopped early</span>
                                            if not r.completed
                                            else None}
                                    </td>
                                    <td class="num">{span(r.seconds)}</td>
                                </tr>
                                for r in today_rows
                            ]}
                        </tbody>
                    </table>
                        if len(today_rows) > 0
                        else None}
                </div>
                <div class="card">
                    <div class="card-head">
                        <h2>Last 7 days</h2>
                        <span class="sum" id="week-total">{"Focused " + span(week_total)}</span>
                    </div>
                    {<p class="empty">No focus time in the last 7 days yet.</p>
                        if len(week_rows) == 0
                        else None}
                    {<div class="scroll-x">
                        <table class="week">
                            <thead>
                                <tr>
                                    <th class="tcol">Task</th>
                                    {[
                                        <th class="num">{day_labels[i]}</th>
                                        for i in range(len(day_labels))
                                    ]}
                                    <th class="num">Total</th>
                                </tr>
                            </thead>
                            <tbody>
                                {[
                                    <tr>
                                        <td class="tcol">
                                            <div class="tname">{t.task_name}</div>
                                            <div class="track">
                                                <div
                                                    class="fill"
                                                    style={{"width": f"{bar_width(t.total, top_total)}%"}}
                                                />
                                            </div>
                                        </td>
                                        {[
                                            <td class={"num" if t.per_day[i] > 0 else "num zero"}>
                                                {cell(t.per_day[i])}
                                            </td>
                                            for i in range(len(t.per_day))
                                        ]}
                                        <td class="num tot">{span(t.total)}</td>
                                    </tr>
                                    for t in week_rows
                                ]}
                            </tbody>
                            <tfoot>
                                <tr>
                                    <th class="tcol">All tasks</th>
                                    {[
                                        <th class="num">{cell(day_sums[i])}</th>
                                        for i in range(len(day_sums))
                                    ]}
                                    <th class="num tot">{span(week_total)}</th>
                                </tr>
                            </tfoot>
                        </table>
                    </div>
                        if len(week_rows) > 0
                        else None}
                </div>
            </div>
        </section>
            if view == "history"
            else None}
    </div>;
}
