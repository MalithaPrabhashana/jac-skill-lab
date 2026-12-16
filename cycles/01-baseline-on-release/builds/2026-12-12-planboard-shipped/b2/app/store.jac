import json;
import os;
import shutil;
import from datetime { date }

glob most_loops: int = 50,
     most_days: int = 10000;

obj Loaded {
    has plan: Plan,
        problems: list[str];
}

def read_day(text: str) -> date | None;

obj Reader {
    has plan: Plan = Plan(name="", start=date(2000, 1, 3)),
        problems: list[str] = [],
        people: dict[str, Person] = {},
        items: dict[str, Item] = {},
        waits: list[tuple[Item, any]] = [],
        named: set[str] = set();

    def note(where: str, what: str);

    def fields(record: dict[str, any], allowed: list[str], where: str);

    def entries(record: dict[str, any], key: str, where: str) -> list[any];

    def name(value: any, where: str) -> str | None;

    def number(value: any, least: int, what: str, where: str) -> int | None;

    def who(value: any, role: str, where: str) -> Person | None;

    def header(record: dict[str, any]);

    def read_people(record: dict[str, any]);

    def read_teams(record: dict[str, any]);

    def make_item(record: dict[str, any], name: str, where: str) -> Item | None;

    def read_done(record: dict[str, any], item: Item, where: str);

    def read_roles(record: dict[str, any], item: Item, where: str);

    def read_items(record: dict[str, any]);

    def read_waits;
}

def read_plan(text: str) -> Loaded;

def load_plan(path: str) -> Loaded;

walker Writer {
    has people: list[str] = [],
        teams: list[dict[str, any]] = [],
        items: list[dict[str, any]] = [];

    can open_plan with Plan entry;

    can person with Person entry;

    can team with Team entry;

    can task with Task entry;

    can approval with Approval entry;

    can milestone with Milestone entry;
    def write(item: Item, record: dict[str, any]);
}

def write_plan(plan: Plan) -> str;

def save_plan(plan: Plan, path: str);
