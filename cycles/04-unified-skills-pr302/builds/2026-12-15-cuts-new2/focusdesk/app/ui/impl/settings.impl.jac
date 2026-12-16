impl SettingsPanel(
    settings: SettingsView, on_change: Callable[[], Coroutine[any, any, None]]
) -> JsxElement {
    has focus: str = str(settings.focus_minutes);
    has rest: str = str(settings.break_minutes);
    has sound: bool = settings.sound;
    has note: str = "";

    async def save(e: any) {
        e.preventDefault();
        if not focus.strip().isdigit() or not rest.strip().isdigit() {
            note = "Use whole minutes.";
            return;
        }
        problem = await save_settings(int(focus.strip()), int(rest.strip()), sound);
        note = problem if problem != "" else "Saved. New lengths apply from the next session.";
        await on_change();
    }

    return <section class="settings card">
        <h2>Settings</h2>
        <form onSubmit={save}>
            <label class="field">
                <span>Focus length (minutes)</span>
                <input
                    id="focus-minutes"
                    type="number"
                    min="1"
                    max="180"
                    value={focus}
                    onInput={lambda (e: any) { focus = e.target.value; }}
                />
            </label>
            <label class="field">
                <span>Break length (minutes)</span>
                <input
                    id="break-minutes"
                    type="number"
                    min="1"
                    max="60"
                    value={rest}
                    onInput={lambda (e: any) { rest = e.target.value; }}
                />
            </label>
            <label class="check">
                <input
                    id="sound"
                    type="checkbox"
                    checked={sound}
                    onChange={lambda (e: any) { sound = e.target.checked; }}
                />
                <span>Play a chime when a session or a break ends</span>
            </label>
            <div class="row">
                <button type="submit" class="primary" id="save-settings">Save</button>
                <button type="button" onClick={lambda { chime("focus_done"); }}>Test chime</button>
            </div>
            <p class="note">{note}</p>
        </form>
    </section>;
}
