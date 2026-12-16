"""The command line: every planboard command, its arguments and its help text."""

import argparse;
import from datetime { date }

def whole_days(text: str) -> int;

def some_days(text: str) -> int;

def a_date(text: str) -> str;

def a_name(text: str) -> str;

def a_slip(text: str) -> str;

def command(sub: any, common: any, name: str, summary: str, about: str) -> any;

def build_parser -> any;
