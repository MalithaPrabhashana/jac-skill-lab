import from "@jac/runtime" { useEffect }
import from main { add_reminder, get_reminders, delete_reminder }

obj ReminderWithDaysAway {
    has id: str;
    has title: str;
    has due_date: str;
    has days_away: int;
}

def calculate_days_away(due_date_str: str) -> int {
    return 0;
}

def get_days_away_text(due_date_str: str) -> str {
    return "";
}

def:pub RemindersPage -> JsxPage {
    has reminders: list[any] = [];
    has title: str = "";
    has date_input: str = "";
    has error_message: str = "";
    has loading: bool = True;

    async def load_reminders {
        raw_reminders: list[any] = await get_reminders();
        reminders = raw_reminders;
        loading = False;
    }

    async def add_new_reminder {
        if not title.strip() or not date_input.strip() {
            error_message = "Please fill in both title and date.";
            return;
        }
        result: any = await add_reminder(title, date_input);
        if isinstance(result, str) {
            error_message = result;
            return;
        }
        title = "";
        date_input = "";
        error_message = "";
        await load_reminders();
    }

    async def remove_reminder(reminder_id: str) {
        await delete_reminder(reminder_id);
        await load_reminders();
    }

    can with [] entry { load_reminders(); }

    <div style={{ maxWidth: "600px", margin: "0 auto" }}>
        <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", marginBottom: "2rem", boxShadow: "0 2px 8px rgba(0,0,0,0.1)" }}>
            <h2 style={{ marginTop: 0 }}>Add a Reminder</h2>
            <div style={{ marginBottom: "1rem" }}>
                <input
                    type="text"
                    placeholder="Reminder title"
                    value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; error_message = ""; }}
                    style={{ width: "100%", padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", marginBottom: "0.5rem", fontSize: "1rem" }}
                />
            </div>
            <div style={{ display: "flex", gap: "0.5rem", marginBottom: "0.5rem" }}>
                <input
                    type="text"
                    placeholder="When? (Friday, Dec 25, 2026-12-25, etc.)"
                    value={date_input}
                    onChange={lambda (e: ChangeEvent) { date_input = e.target.value; error_message = ""; }}
                    style={{ flex: 1, padding: "0.75rem", border: "1px solid #ddd", borderRadius: "4px", boxSizing: "border-box", fontSize: "1rem" }}
                />
                <button
                    onClick={lambda { add_new_reminder(); }}
                    style={{ padding: "0.75rem 1.5rem", backgroundColor: "#4CAF50", color: "white", border: "none", borderRadius: "4px", cursor: "pointer", fontSize: "1rem", fontWeight: "bold" }}
                >Add</button>
            </div>
            {error_message and <p style={{ color: "#d32f2f", margin: "0.5rem 0 0", fontSize: "0.9rem" }}>{error_message}</p>}
        </div>

        <div style={{ backgroundColor: "white", padding: "2rem", borderRadius: "8px", boxShadow: "0 2px 8px rgba(0,0,0,0.1)" }}>
            <h2 style={{ marginTop: 0 }}>Your Reminders</h2>
            {loading and <p style={{ color: "#666" }}>Loading...</p>}
            {not loading and len(reminders) == 0 and <p style={{ color: "#999" }}>No reminders yet. Add one above!</p>}
            {not loading and len(reminders) > 0 and <>
                {<RemindersList reminders={reminders} onDelete={remove_reminder} />}
            </>}
        </div>
    </div>
}

def:pub RemindersList(reminders: list[any], onDelete: Callable) -> JsxElement {
    result: list[any] = [];
    for reminder in reminders {
        result.append(<ReminderItem reminder={reminder} onDelete={lambda { onDelete(reminder.id); }} />);
    }
    return <>{result}</>;
}

def:pub ReminderItem(reminder: any, onDelete: Callable) -> JsxElement {
    <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", padding: "1rem", borderBottom: "1px solid #eee", gap: "1rem" }}>
        <div style={{ flex: 1 }}>
            <p style={{ margin: "0 0 0.25rem", fontSize: "1.1rem", fontWeight: "500", color: "#333" }}>{reminder.title}</p>
            <p style={{ margin: 0, fontSize: "0.9rem", color: "#666" }}>📅 {reminder.due_date}</p>
        </div>
        <button
            onClick={lambda { onDelete(); }}
            style={{ padding: "0.5rem 1rem", backgroundColor: "#f44336", color: "white", border: "none", borderRadius: "4px", cursor: "pointer" }}
        >Delete</button>
    </div>
}
