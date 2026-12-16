"""The command line: what each command takes, its help text, and parsing argv into Args."""

obj Spec {
    has name: str,
        usage: str,
        summary: str,
        details: str,
        positionals: list[str] = [],
        optional: int = 0,
        options: dict[str, bool] = {};
}

obj Args {
    has command: str = "",
        positionals: list[str] = [],
        values: dict[str, str] = {},
        flags: list[str] = [],
        file: str = "plan.json",
        help: bool = False;

    def has_flag(flag: str) -> bool;
    def value(option: str) -> str | None;
}

def specs -> list[Spec];
def spec_named(called: str) -> Spec | None;
def parse_args(argv: list[str]) -> Args;
def main_help -> str;
def command_help(spec: Spec) -> str;
