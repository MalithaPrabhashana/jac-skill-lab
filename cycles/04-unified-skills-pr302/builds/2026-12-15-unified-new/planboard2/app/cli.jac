"""The command line planboard takes: its commands, their arguments and the help each one prints."""
import argparse;

def command(
    subs: any, common: argparse.ArgumentParser, called: str, summary: str, about: str
) -> argparse.ArgumentParser;

def slip_arg(text: str) -> tuple[str, int];

def build_parser -> argparse.ArgumentParser;
