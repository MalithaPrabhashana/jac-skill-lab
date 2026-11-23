import from "@jac/runtime" { ChangeEvent, FormEvent }
import from store { add_reminder, list_reminders, delete_reminder, ReminderDisplay }

def:pub RemindersPage -> JsxPage {
    has reminders: list[ReminderDisplay] = [];
    has title: str = "";
    has dateInput: str = "";
    has error: str = "";

    can with entry { load(); }

    async def load {
        reminders = await list_reminders();
    }

    async def addReminder(e: FormEvent) {
        e.preventDefault();
        if not title.strip() { return; }

        result = await add_reminder(title, dateInput);

        if result is None {
            error = "Invalid date. Try 'Friday', 'Nov 25', or '2026-11-25'";
            return;
        }

        error = "";
        title = "";
        dateInput = "";
        await load();
    }

    async def deleteReminder(reminderID: str) {
        success: bool = False;
        success = await delete_reminder(reminderID);
        if success { await load(); }
    }

    def daysAwayText(daysAway: int) -> str {
        if daysAway == 0 { return "Today"; }
        if daysAway == 1 { return "Tomorrow"; }
        if daysAway == -1 { return "Yesterday"; }
        if daysAway > 0 { return f"{daysAway} days away"; }
        return f"{-daysAway} days ago";
    }

    <div style={{ maxWidth: "600px", margin: "0 auto", fontFamily: "system-ui, sans-serif" }}>
        <form onSubmit={addReminder} style={{ marginBottom: "30px", display: "flex", flexDirection: "column", gap: "10px" }}>
            <input placeholder="Reminder title" value={title}
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                style={{ padding: "10px", fontSize: "14px", border: "1px solid #ccc", borderRadius: "4px" }}/>
            <input placeholder="When? (e.g., Friday, Nov 25, 2026-11-25)" value={dateInput}
                onChange={lambda (e: ChangeEvent) { dateInput = e.target.value; }}
                style={{ padding: "10px", fontSize: "14px", border: "1px solid #ccc", borderRadius: "4px" }}/>
            <button type="submit"
                style={{ padding: "10px", cursor: "pointer", backgroundColor: "#007bff", color: "white", border: "none", borderRadius: "4px", fontWeight: "bold" }}>Add Reminder</button>
        </form>

        {error and <div style={{ color: "#d32f2f", marginBottom: "20px", padding: "10px", backgroundColor: "#ffebee", borderRadius: "4px" }}>
            {error}
        </div>}

        <div>
            {len(reminders) == 0 and <p style={{ color: "#666", textAlign: "center" }}>No reminders yet</p>}
            {len(reminders) > 0 and <ul style={{ listStyle: "none", padding: "0", margin: "0" }}>
                {[
                    <li key={r.id} style={{ marginBottom: "12px", padding: "12px", border: "1px solid #e0e0e0", borderRadius: "4px", backgroundColor: "#fafafa" }}>
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "start" }}>
                            <div>
                                <p style={{ margin: "0 0 4px 0", fontWeight: "bold", fontSize: "16px" }}>{r.title}</p>
                                <p style={{ margin: "0 0 4px 0", color: "#666", fontSize: "14px" }}>{r.formatted_date}</p>
                                <p style={{ margin: "0", color: "#999", fontSize: "12px" }}>
                                    {daysAwayText(r.days_away)}
                                </p>
                            </div>
                            <button onClick={lambda { deleteReminder(r.id); }}
                                style={{ padding: "6px 12px", cursor: "pointer", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px", fontSize: "12px" }}>Delete</button>
                        </div>
                    </li>
                    for r in reminders
                ]}
            </ul>}
        </div>
    </div>
}
