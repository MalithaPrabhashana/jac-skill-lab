import from store { ReminderView, add_reminder, list_reminders, delete_reminder }

def:pub RemindersPage -> JsxPage {
    has reminders: list[ReminderView] = [],
        title: str = "",
        when_text: str = "",
        error: str = "";

    can with entry {
        load();
    }

    async def load {
        reminders = await list_reminders();
    }

    async def add(e: FormEvent) {
        e.preventDefault();
        made: ReminderView | None = None;
        made = await add_reminder(title, when_text);
        if made is None {
            error = "Couldn't add that reminder. Make sure there's a title and a date we can understand, like 'Friday' or 'March 3'.";
            return;
        }
        error = "";
        title = "";
        when_text = "";
        await load();
    }

    async def remove(id: str) {
        await delete_reminder(id);
        await load();
    }

    <div>
        <h1>My reminders</h1>
        <form onSubmit={add}>
            <input
                value={title}
                placeholder="Title"
                onChange={lambda (e: ChangeEvent) { title = e.target.value; }}
            />
            <input
                value={when_text}
                placeholder="When (e.g. Friday, March 3, 2027-12-25)"
                onChange={lambda (e: ChangeEvent) { when_text = e.target.value; }}
            />
            <button type="submit">Add reminder</button>
        </form>
        {<p>{error}</p> if error else None}
        <ul>
            {[
                <li key={r.id}>
                    {r.title + " — " + r.date_label + " (" + r.relative + ")"}
                    <button onClick={lambda { remove(r.id); }}>Delete</button>
                </li>
                for r in reminders
            ]}
        </ul>
        {<p>You have no reminders yet.</p> if not reminders else None}
    </div>
}
