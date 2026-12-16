"""The plotkeeper command line: its commands, their help, and the exit status each outcome gives.

0 when a command worked, 1 for a name the garden does not have, 2 for a command line that is wrong.
"""
import sys;
import from datetime { date }

obj BadCommandLine(Exception) {}

obj Command {
    has name: str,
        args: str,
        summary: str,
        details: str,
        least: int = 0,
        most: int = 0,
        flags: list[str] = [],
        valued: list[str] = [];
}

obj Parsed {
    has words: list[str] = [],
        flags: set[str] = set(),
        values: dict[str, str] = {};
}

glob OK: int = 0,
     WRONG_NAME: int = 1,
     WRONG_COMMAND_LINE: int = 2;

def commands -> list[Command];
def find_command(name: str) -> Command | None;
def main_help -> str;
def command_help(cmd: Command) -> str;
def parse(cmd: Command, args: list[str]) -> Parsed;
def whole_number(text: str, what: str) -> int;
def today_of(parsed: Parsed) -> date;
def perform(cmd: Command, parsed: Parsed) -> str;
def run_cli(argv: list[str]) -> int;
