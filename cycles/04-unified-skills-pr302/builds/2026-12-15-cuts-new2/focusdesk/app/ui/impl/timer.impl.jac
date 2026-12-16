impl TimerPanel(
    timer: TimerView,
    remaining: float,
    settings: SettingsView,
    picked_name: str,
    on_start: Callable[[], Coroutine[any, any, None]],
    on_pause: Callable[[], Coroutine[any, any, None]],
    on_resume: Callable[[], Coroutine[any, any, None]],
    on_stop: Callable[[], Coroutine[any, any, None]],
) -> JsxElement {
    idle = timer.phase == "idle";
    shown = float(settings.focus_minutes * 60) if idle else remaining;
    done = 0.0
        if idle or timer.length == 0
        else min(1.0, max(0.0, 1.0 - remaining / float(timer.length)));
    ring = 2.0 * 3.14159265 * 90.0;
    title = "Ready" if idle else ("Focus" if timer.phase == "focus" else "Break");
    subject = (picked_name if picked_name != "" else "Pick a task on the left")
        if idle
        else (timer.task_name if timer.phase == "focus" else "Step away for a moment");

    return <section class={"timer " + timer.phase + ("" if timer.running or idle else " paused")}>
        <div class="phase">{title + ("" if timer.running or idle else " · paused")}</div>
        <div class="face">
            <svg viewBox="0 0 200 200" class="ring" aria-hidden="true">
                <circle cx="100" cy="100" r="90" class="track" />
                <circle
                    cx="100"
                    cy="100"
                    r="90"
                    class="progress"
                    stroke-dasharray={str(ring)}
                    stroke-dashoffset={str(ring * (1.0 - done))}
                    transform="rotate(-90 100 100)"
                />
            </svg>
            <div class="time" id="time-left">{clock_text(shown)}</div>
        </div>
        <div class="subject">{subject}</div>
        <div class="controls">
            {<button
                type="button"
                class="primary big"
                id="start"
                disabled={picked_name == ""}
                onClick={on_start}
            >{"Start focus · " + str(settings.focus_minutes) + " min"}</button>
                if idle
                else <div class="row">
                    {<button type="button" class="big" id="pause" onClick={on_pause}>Pause</button>
                        if timer.running
                        else <button
                            type="button"
                            class="primary big"
                            id="resume"
                            onClick={on_resume}
                        >Resume</button>}
                    <button type="button" class="big danger-outline" id="stop" onClick={on_stop}>
                        {"Stop" if timer.phase == "focus" else "Skip break"}
                    </button>
                </div>}
        </div>
        <p class="hint">
            {(
                "Focus "
                + str(settings.focus_minutes)
                + " min, then a "
                + str(settings.break_minutes)
                + " min break."
            )
                if idle
                else (
                    "Then a " + str(settings.break_minutes) + " min break."
                        if timer.phase == "focus"
                        else "Next focus session starts when you are ready."
                )}
        </p>
    </section>;
}
