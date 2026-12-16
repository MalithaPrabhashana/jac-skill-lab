"""What each planboard command does to the plan, and the lines of text it answers with."""

import from datetime { date }

def checked_name(called: str, what: str) -> str;
def checked_date(text: str, what: str) -> str;
def table(rows: list[list[str]]) -> list[str];
def days(n: int) -> str;
def status_of(it: Item) -> str;
def new_item_name(called: str) -> str;
def cmd_init(path: str, project: str, start: str) -> list[str];
def cmd_add_person(called: str) -> list[str];
def cmd_add_team(called: str) -> list[str];
def cmd_join(who: str, team_names: list[str]) -> list[str];
def cmd_add_task(called: str, estimate: int) -> list[str];
def cmd_add_approval(called: str, approver: str) -> list[str];
def cmd_add_milestone(called: str) -> list[str];
def cmd_done(called: str) -> list[str];
def cmd_holiday(day: str) -> list[str];
def cmd_items -> list[str];
def cmd_people -> list[str];
def cmd_teams -> list[str];
def cmd_show(called: str) -> list[str];
def wait_line(it: Item, e: Waits) -> str;
def cmd_assign(called: str, who: str, role: str) -> list[str];
def cmd_wait(called: str, on: str, gap: int, reason: str) -> list[str];
def cmd_person(called: str) -> list[str];
def cmd_team(called: str) -> list[str];
def steps_text(n: int) -> str;
def cmd_blocked_by(called: str) -> list[str];
def cmd_impact(called: str) -> list[str];
def cmd_ready -> list[str];
def cmd_unowned(called: str) -> list[str];
def parse_slip(text: str) -> tuple[str, int];
def schedule_lines(sched: Schedule) -> list[str];
def cmd_schedule(what_if: str) -> list[str];
def plan_findings(path: str) -> list[str];
