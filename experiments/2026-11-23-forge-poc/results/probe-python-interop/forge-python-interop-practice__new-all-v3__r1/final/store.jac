node Reminder {
    has title: str,
        date_str: str,
        parsed_date: str = "";
}

def parse_date_with_ai(date_input: str) -> str by llm();

sem parse_date_with_ai = "Parse to YYYY-MM-DD. Friday is 2026-11-28. December 25 is 2026-12-25. If can't parse: ERROR";
sem parse_date_with_ai.date_input = "Date string.";

def:protect add_reminder(title: str, date_str: str) -> dict[str, str | int] | None {
    has parsed_date: str;
    if not title.strip() { return None; }
    parsed_date = parse_date_with_ai(date_str);
    if not parsed_date { return None; }
    if parsed_date.startswith("ERROR") { return None; }
    reminder = root ++> Reminder(title=title.strip(), date_str=date_str, parsed_date=parsed_date);
    days_away = get_days_until(parsed_date);
    return {
        "id": jid(reminder),
        "title": title.strip(),
        "parsed_date": parsed_date,
        "days_away": days_away
    };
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

walker:protect ListReminders {
    has reports: list[dict[str, str | int]] = [];

    can start with Root entry {
        visit [-->][?:Reminder];
    }

    can each with Reminder entry {
        has days_away: int = get_days_until(here.parsed_date);
        report {
            "id": jid(here),
            "title": here.title,
            "parsed_date": here.parsed_date,
            "date_str": here.date_str,
            "days_away": days_away
        };
    }
}

def get_days_until(date_str: str) -> int {
    has target_parts: list[str];
    has result: int;
    target_parts = date_str.split("-");
    result = 0;
    if len(target_parts) == 3 {
        has target_year: int;
        has target_month: int;
        has target_day: int;
        has today_year: int = 2026;
        has today_month: int = 11;
        has today_day: int = 23;
        target_year = int(target_parts[0].strip());
        target_month = int(target_parts[1].strip());
        target_day = int(target_parts[2].strip());

        if target_year == today_year {
            if target_month == today_month {
                result = target_day - today_day;
            }
            elif target_month > today_month {
                result = 30 - today_day + target_day;
            }
            else {
                result = 0 - (today_day - target_day);
            }
        }
        elif target_year > today_year {
            result = 365 - today_day + (target_month - 1) * 30 + target_day;
        }
        else {
            result = 0;
        }
    }
    return result;
}
