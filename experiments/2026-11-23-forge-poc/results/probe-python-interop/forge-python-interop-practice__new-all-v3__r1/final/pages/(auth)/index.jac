import from store { add_reminder, delete_reminder, ListReminders }

def:pub HomePage -> JsxPage {
    has reminders: list[dict[str, any]] = [],
        title: str = "",
        date_input: str = "",
        error: str = "",
        loading: bool = False;

    can with entry { load(); }

    async def load {
        res = root spawn ListReminders();
        reminders = res.reports;
    }

    async def addReminder(e: FormEvent) {
        e.preventDefault();
        if not title.strip() {
            error = "Please enter a title";
            return;
        }
        if not date_input.strip() {
            error = "Please enter a date";
            return;
        }

        loading = True;
        error = "";

        result = await add_reminder(title, date_input);
        loading = False;

        if result is None {
            error = "Could not parse date. Try 'Friday', 'December 25', 'next Tuesday', etc.";
            return;
        }

        title = "";
        date_input = "";
        await load();
    }

    async def removeReminder(id: str) {
        await delete_reminder(id);
        await load();
    }

    <div>
        <h1>Reminders</h1>
        <form onSubmit={addReminder}>
            <div style={{"marginBottom": "15px"}}>
                <input placeholder="Reminder title" value={title}
                    onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
                    style={{"display": "block", "margin": "0 0 10px 0", "padding": "8px", "width": "100%", "boxSizing": "border-box"}}/>
                <input placeholder="When? (e.g., Friday, next Tuesday, December 25)" value={date_input}
                    onChange={lambda (e: ChangeEvent) { date_input = e.target.value; }}
                    style={{"display": "block", "margin": "0 0 10px 0", "padding": "8px", "width": "100%", "boxSizing": "border-box"}}/>
                <button type="submit" disabled={loading} style={{"padding": "10px 20px", "cursor": "pointer"}}>
                    {"Adding..." if loading else "Add Reminder"}
                </button>
            </div>
        </form>
        {error and <p style={{"color": "red"}}>{error}</p>}
        {len(reminders) == 0 and <p>No reminders yet. Add one above!</p>}
        {len(reminders) > 0 and
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={r["id"]} style={{"padding": "15px", "margin": "10px 0", "border": "1px solid #ddd", "borderRadius": "4px"}}>
                        <div>
                            <strong>{r["title"]}</strong>
                        </div>
                        <div style={{"fontSize": "0.9em", "color": "#666", "marginTop": "5px"}}>
                            {r["parsed_date"]} ({"today" if r["days_away"] == 0 else "tomorrow" if r["days_away"] == 1 else ((r["days_away"] as str) + " days away")})
                        </div>
                        <button onClick={lambda { removeReminder(r["id"]); }} style={{"marginTop": "10px", "padding": "5px 10px", "background": "#ff4444", "color": "white", "border": "none", "borderRadius": "3px", "cursor": "pointer"}}>Delete</button>
                    </li>
                    for r in reminders
                ]}
            </ul>
        }
    </div>
}
