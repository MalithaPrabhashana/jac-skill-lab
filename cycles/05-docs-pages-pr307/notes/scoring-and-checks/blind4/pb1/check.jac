"""Checks a plan file someone edited by hand: loops, misshapen items and names that do not exist."""
import json;

def is_whole(v: any) -> bool;
def field_problems(data: dict[str, any]) -> list[str];
def people_problems(data: dict[str, any], people: set[str]) -> list[str];
def team_problems(data: dict[str, any], people: set[str]) -> list[str];
def item_problems(
    idata: dict[str, any], label: str, people: set[str], items: set[str]
) -> list[str];
def items_problems(data: dict[str, any], people: set[str]) -> list[str];
def loop_problems(data: dict[str, any]) -> list[str];
def plan_problems(data: dict[str, any]) -> list[str];
