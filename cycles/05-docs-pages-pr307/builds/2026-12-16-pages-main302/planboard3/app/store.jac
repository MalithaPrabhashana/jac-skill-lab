"""The plan file: reading plan.json into the graph, writing it back, and what is wrong with a hand-edited one.

The file is one JSON object: project, start, holidays, people, teams (each with members) and items. Each item has a
name and a kind; a task has an estimate, lead and helpers, an approval an approver, and any item its waits_for list.
"""

import json;
import os;

def read_doc(path: str) -> any;
def problems(doc: any) -> list[str];
def build(doc: any);
def to_doc -> dict[str, any];
def load(path: str);
def save(path: str);
