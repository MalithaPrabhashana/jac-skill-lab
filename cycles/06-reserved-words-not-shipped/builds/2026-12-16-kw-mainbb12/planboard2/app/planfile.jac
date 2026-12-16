"""The plan file: reads plan.json into the graph, noting each problem it finds, and writes the graph back."""
import json;
import os;
import from datetime { date }

def load_plan(path: str) -> list[str];

def decode_plan(data: any) -> list[str];

def read_date(raw: any) -> date | None;

def read_names(raw: any, where: str, problems: list[str]) -> list[str];

def read_item(raw: any, index: int, problems: list[str]) -> Item | None;

def read_staff(raw: dict[str, any], item: Item, problems: list[str]);

def read_waits(raw: dict[str, any], item: Item, problems: list[str]);

def encode_plan -> dict[str, any];

def encode_item(item: Item) -> dict[str, any];

def save_plan(path: str);
