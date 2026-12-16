"""The questions planboard answers about a plan: chains of waits, the schedule and the plan's problems, as plain text."""

import from datetime { date }

def step_rows(found: list[Step]) -> list[str];

def note_loop(it: Item, s: Session);

def cmd_blocked_by(args: any, s: Session);

def cmd_impact(args: any, s: Session);

def cmd_ready(s: Session);

def cmd_unowned(args: any, s: Session);

def workdays(n: int) -> str;

def slot_dates(sl: Slot, cal: WorkCalendar) -> tuple[str, str];

def finish_of(sched: Schedule, cal: WorkCalendar) -> date;

def schedule_lines(sched: Schedule, cal: WorkCalendar, project: str) -> list[str];

def need_calendar -> WorkCalendar;

def cmd_schedule(args: any, s: Session);

def cmd_check(s: Session);
