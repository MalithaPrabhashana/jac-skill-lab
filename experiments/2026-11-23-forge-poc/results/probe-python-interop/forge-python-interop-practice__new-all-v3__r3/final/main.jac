import {datetime};
import from jaclang.byllm.lib { Model }

node Root;
node Reminder {
    has title: str;
    has due_date: str;
    has uid: str;
}

obj ParsedDate {
    has year: int;
    has month: int;
    has day: int;
    has is_valid: bool;
}

obj ReminderWithId {
    has id: str;
    has title: str;
    has due_date: str;
}

obj AddReminderResult {
    has success: bool;
    has reminder: ReminderWithId | None = None;
    has error: str = "";
}

glob llm = Model(model_name="gpt-4o-mini");

def parse_date_string(input: str) -> ParsedDate by llm();
sem parse_date_string = "Parse a natural language date string (like 'Friday', 'next Monday', 'December 25', '2026-12-25', etc.) into a ParsedDate with year, month (1-12), and day (1-31). Return is_valid=false if the input is not a valid date reference. Today is 2026-11-23.";
sem parse_date_string.input = "A natural language date string from the user.";

walker GetRemindersWalker {
    has reminders: list[ReminderWithId] = [];
    can start with Root entry {
        visit [here -->][?:Reminder];
    }
    can process with Reminder entry {
        self.reminders.append(ReminderWithId(id=here.uid, title=here.title, due_date=here.due_date));
    }
}

walker DeleteReminderWalker {
    has target_id: str;
    has deleted: bool = False;
    can start with Root entry {
        visit [here -->][?:Reminder];
    }
    can process with Reminder entry {
        if here.uid == self.target_id {
            del here;
            self.deleted = True;
        }
    }
}

glob _reminder_counter: int = 0;

def:protect add_reminder(title: str, date_str: str) -> AddReminderResult {
    result: AddReminderResult = AddReminderResult(success=False);
    parsed: ParsedDate = ParsedDate(year=0, month=0, day=0, is_valid=False);

    parsed = parse_date_string(date_str);

    if not parsed.is_valid {
        result.error = "Could not parse that date. Try something like 'Friday', 'December 25', or '2026-12-25'.";
        return result;
    }

    due_date: str = f"{parsed.year:04d}-{parsed.month:02d}-{parsed.day:02d}";
    _reminder_counter = _reminder_counter + 1;
    reminder_id: str = f"reminder_{_reminder_counter}";
    reminder: Reminder = root ++> Reminder(title=title, due_date=due_date, uid=reminder_id);
    result.success = True;
    result.reminder = ReminderWithId(id=reminder_id, title=reminder.title, due_date=reminder.due_date);
    return result;
}

def:protect get_reminders() -> list[ReminderWithId] {
    w: GetRemindersWalker = GetRemindersWalker();
    root spawn w;
    return w.reminders;
}

def:protect delete_reminder(reminder_id: str) -> bool {
    w: DeleteReminderWalker = DeleteReminderWalker(target_id=reminder_id);
    root spawn w;
    return w.deleted;
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
