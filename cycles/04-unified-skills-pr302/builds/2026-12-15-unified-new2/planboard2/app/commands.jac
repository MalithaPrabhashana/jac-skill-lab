"""What each command does to the plan and prints, and run_cli, which turns argv into an Outcome."""
import os;

obj Outcome {
    has code: int = 0,
        out: list[str] = [],
        err: list[str] = [];

    def say(line: str);
}

def run_cli(argv: list[str]) -> Outcome;
def dispatch(a: Args, o: Outcome);
def open_plan(a: Args, o: Outcome, changing: bool);
def check_name(what: str, called: str) -> str;
def whole_number(option: str, text: str, least: int) -> int;
def table(rows: list[list[str]]) -> list[str];
def days_text(n: int) -> str;
def item_line(item: Item) -> list[str];
def people_text(item: Item) -> str;
def cmd_init(a: Args, o: Outcome);
def cmd_add(a: Args, o: Outcome);
def cmd_join(a: Args, o: Outcome);
def cmd_leave(a: Args, o: Outcome);
def cmd_assign(a: Args, o: Outcome);
def cmd_unassign(a: Args, o: Outcome);
def cmd_wait(a: Args, o: Outcome);
def cmd_unwait(a: Args, o: Outcome);
def cmd_done(a: Args, o: Outcome);
def cmd_list(a: Args, o: Outcome);
def cmd_show(a: Args, o: Outcome);
def show_item(item: Item, o: Outcome);
def show_person(person: Person, o: Outcome);
def show_team(team: Team, o: Outcome);
def wait_text(link: WaitsFor, other: Item) -> str;
def reached_rows(found: list[Reached]) -> list[list[str]];
def cmd_chain(a: Args, o: Outcome, backward: bool);
def cmd_ready(a: Args, o: Outcome);
def cmd_unowned(a: Args, o: Outcome);
def slot_dates(cal: Calendar, s: Slot) -> tuple[str, str];
def finish_date(cal: Calendar, end: int) -> str;
def cmd_schedule(a: Args, o: Outcome);
def cmd_check(a: Args, o: Outcome);
