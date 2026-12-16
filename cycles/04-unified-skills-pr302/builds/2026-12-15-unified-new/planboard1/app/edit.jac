"""Changes to the plan: adding things, assigning people, joining items by waits, marking work done."""

def fresh_name(name: str);
def add_person(name: str) -> str;
def add_team(name: str) -> str;
def join_team(person_name: str, team_name: str) -> str;
def leave_team(person_name: str, team_name: str) -> str;
def add_task(name: str, estimate: int, title: str) -> str;
def add_approval(name: str, approver_name: str, title: str) -> str;
def add_milestone(name: str, title: str) -> str;
def add_holiday(day: str) -> str;
def mark_done(name: str) -> str;
def reopen(name: str) -> str;
def assign(item_name: str, person_name: str, role: str) -> str;
def unassign(item_name: str, person_name: str) -> str;
def add_wait(item_name: str, on_name: str, gap: int | None, reason: str | None) -> str;
def wait_detail(gap: int, reason: str) -> str;
def remove_wait(item_name: str, on_name: str) -> str;
