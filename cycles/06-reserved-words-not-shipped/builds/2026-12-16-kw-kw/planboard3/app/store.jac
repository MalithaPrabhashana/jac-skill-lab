"""The plan file: reading and writing plan.json, finding what is wrong in it, and building the graph from it."""

import json;
import os;
import from datetime { date }

glob KINDS: list[str] = ["task", "approval", "milestone"];

def text_of(v: any) -> str;
def list_of(v: any) -> list[any];
def int_of(v: any) -> int | None;
def is_date(v: any) -> bool;
def read_doc(path: str) -> dict[str, any];
def write_doc(path: str, doc: dict[str, any]);
def doc_problems(doc: dict[str, any]) -> list[str];
def item_problems(raw: any, at: int, people: set[str], names: set[str]) -> list[str];
def clear_graph;
def build(doc: dict[str, any]);
def to_doc -> dict[str, any];
def load_plan(path: str);
def save_plan(path: str);
def new_plan(path: str, project: str, start: str);
