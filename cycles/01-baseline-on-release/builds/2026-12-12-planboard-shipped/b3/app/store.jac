import json;
import os;

obj Waited {
    has item: Item,
        where: str,
        value: any;
}

obj Reader {
    has plan: Plan,
        problems: list[str] = [],
        people: dict[str, Person] = {},
        items: dict[str, Item] = {},
        waits: list[Waited] = [];

    def fault(where: str, text: str);

    def record(value: any, where: str, known: list[str]) -> dict[str, any] | None;

    def listed(held: dict[str, any], key: str, where: str) -> list[any];

    def needed(held: dict[str, any], key: str, where: str) -> str | None;

    def misplaced(held: dict[str, any], keys: list[str], where: str, why: str);

    def read_wait(waited: Waited);

    def read_kind(kind: any, name: str, held: dict[str, any], where: str) -> Item;

    def one_person(held: dict[str, any], key: str, where: str) -> Person | None;

    def text(value: any, key: str, where: str) -> str | None;

    def count(value: any, key: str, where: str) -> int | None;

    def fresh(value: any, where: str, taken: Iterable[str]) -> str | None;

    def known_person(value: any, key: str, where: str) -> Person | None;

    def attempt(where: str, change: Callable[[], None]);

    def read(doc: any);

    def read_header(held: dict[str, any]);

    def read_team(value: any, place: str, taken: set[str]);

    def read_item(value: any, place: str);

    def read_done(held: dict[str, any], where: str) -> bool;

    def read_task(name: str, held: dict[str, any], where: str) -> Task;

    def read_approval(name: str, held: dict[str, any], where: str) -> Approval;

    def read_milestone(name: str, held: dict[str, any], where: str) -> Milestone;
}

def read_doc(path: str) -> any;

def inspect(path: str) -> Reader;

def load(path: str) -> Plan;

def item_doc(item: Item) -> dict[str, any];

def plan_doc(plan: Plan) -> dict[str, any];

def plan_text(plan: Plan) -> str;

def create(plan: Plan, path: str);

def save(plan: Plan, path: str);
