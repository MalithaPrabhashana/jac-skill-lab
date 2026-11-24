import from jaclang.byllm.lib { OutputConversionError, Model }
import datetime;

node Reminder {
    has title: str;
    has date: str;
}

obj ParseResult {
    has date: str | None = None;
    has error: str | None = None;
}

obj ReminderDisplay {
    has id: str;
    has title: str;
    has date: str;
    has formatted_date: str;
    has days_away: int;
}

glob llm = Model(model_name="gpt-4o-mini");

def parse_natural_date(input_text: str) -> ParseResult by llm();
sem parse_natural_date = "Parse date from natural language. Today is 2026-11-23. Return YYYY-MM-DD or null date if invalid.";
sem parse_natural_date.input_text = "Date string from user like 'Friday', 'Nov 25', or '2026-11-25'.";

def days_away(date_str: str) -> int {
    today = datetime.date(2026, 11, 23);
    target = datetime.datetime.strptime(date_str, "%Y-%m-%d").date();
    delta = target - today;
    return delta.days;
}

def format_date(date_str: str) -> str {
    d = datetime.datetime.strptime(date_str, "%Y-%m-%d");
    return d.strftime("%A, %B %d, %Y");
}

async def:pub add_reminder(title: str, date_input: str) -> Reminder | None {
    if not title.strip() { return None; }

    result: ParseResult | None = None;
    try {
        result = parse_natural_date(date_input.strip());
    } except OutputConversionError {
        return None;
    }

    if result is None or result.date is None {
        return None;
    }

    return root ++> Reminder(title=title.strip(), date=result.date);
}

def:pub list_reminders -> list[ReminderDisplay] {
    reminders: list[Reminder] = [root -->][?:Reminder];
    sorted_reminders = sorted(reminders, key=lambda (r: Reminder) -> str { return r.date; });

    display_list: list[ReminderDisplay] = [];
    for r in sorted_reminders {
        display_list.append(ReminderDisplay(
            id=jid(r),
            title=r.title,
            date=r.date,
            formatted_date=format_date(r.date),
            days_away=days_away(r.date)
        ));
    }
    return display_list;
}

def:pub delete_reminder(reminder_id: str) -> bool {
    for r in [root -->][?:Reminder] {
        if jid(r) == reminder_id {
            del r;
            return True;
        }
    }
    return False;
}
