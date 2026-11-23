"""Reminders on the user's root. The date is typed in free form and parsed into a real date."""

import from dateutil.parser { parse, ParserError }
import from datetime { date }

node Reminder {
    has title: str,
        due: str;    # ISO date, e.g. "2031-01-05"
}

obj ReminderView {
    has id: str = "",
        title: str = "",
        date_label: str = "",
        relative: str = "";
}

def due_date(r: Reminder) -> date {
    parts = r.due.split("-");
    return date(int(parts[0]), int(parts[1]), int(parts[2]));
}

def due_key(r: Reminder) -> str {
    return r.due;
}

def relative_label(d: date) -> str {
    delta = (d - date.today()).days;
    if delta == 0 {
        return "today";
    } elif delta == 1 {
        return "in 1 day";
    } elif delta > 1 {
        return f"in {delta} days";
    } elif delta == -1 {
        return "1 day ago";
    } else {
        return f"{-delta} days ago";
    }
}

def view(r: Reminder) -> ReminderView {
    d = due_date(r);
    return ReminderView(
        id=jid(r), title=r.title, date_label=d.strftime("%a, %b %d, %Y"), relative=relative_label(d)
    );
}

def:protect add_reminder(title: str, when_text: str) -> ReminderView | None {
    clean = title.strip();
    if clean == "" {
        return None;
    }
    d = date.today();
    try {
        d = parse(when_text, fuzzy=True).date();
    } except ParserError {
        d = d;
    }
    made = root ++> Reminder(title=clean, due=d.isoformat());
    return view(made);
}

def:protect list_reminders -> list[ReminderView] {
    items = sorted([root -->][?:Reminder], key=due_key);
    return [view(r) for r in items];
}

def:protect delete_reminder(reminder_id: str) -> bool {
    for r in [root -->][?:Reminder] {
        if jid(r) == reminder_id {
            del r;
            return True;
        }
    }
    return False;
}
