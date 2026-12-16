"""The plan file: reading plan.json into the graph and writing the graph back as JSON."""
import json;
import os;
import from datetime { date }

def new_plan(project: str, start: str) -> Plan;
def parse_day(text: str) -> date | None;
def read_doc(path: str) -> dict[str, any];
def build(doc: dict[str, any]) -> Plan;
def to_doc(plan: Plan) -> dict[str, any];
def load(path: str) -> Plan;
def save(plan: Plan, path: str);
def text_of(value: any) -> str;
def list_of(value: any) -> list[any];
def count_of(value: any) -> int | None;
