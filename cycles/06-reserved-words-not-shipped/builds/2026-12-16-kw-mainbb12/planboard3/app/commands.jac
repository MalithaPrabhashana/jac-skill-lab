"""The commands that change the plan or show its items, people and teams, as lines of plain text."""

import os;
import from datetime { date }

obj Session {
    has path: str,
        out: list[str] = [],
        problems: list[Problem] = [],
        notes: list[str] = [],
        status: int = 0;

    def say(line: str);
}

def table(rows: list[list[str]]) -> list[str];

def days(n: int) -> str;

def length_of(it: Item) -> str;

def state_of(it: Item) -> str;

def people_on(it: Item) -> str;

def cmd_init(args: any, s: Session);

def cmd_info(s: Session);

def cmd_add_person(args: any, s: Session);

def cmd_add_team(args: any, s: Session);

def cmd_join(args: any, s: Session);

def cmd_leave(args: any, s: Session);

def fresh_name(name: str) -> str;

def cmd_add_task(args: any, s: Session);

def cmd_add_approval(args: any, s: Session);

def cmd_add_milestone(args: any, s: Session);

def cmd_done(args: any, s: Session);

def cmd_reopen(args: any, s: Session);

def cmd_items(s: Session);

def cmd_people(s: Session);

def cmd_teams(s: Session);

def link_rows(links: list[Link]) -> list[str];

def cmd_show(args: any, s: Session);

def need_task(it: Item) -> Task;

def cmd_assign(args: any, s: Session);

def cmd_unassign(args: any, s: Session);

def cmd_approver(args: any, s: Session);

def cmd_wait(args: any, s: Session);

def cmd_unwait(args: any, s: Session);

def roles_of(p: Person) -> list[list[str]];

def cmd_person(args: any, s: Session);

def open_leads(p: Person) -> int;

def cmd_team(args: any, s: Session);

def cmd_add_holiday(args: any, s: Session);

def cmd_remove_holiday(args: any, s: Session);
