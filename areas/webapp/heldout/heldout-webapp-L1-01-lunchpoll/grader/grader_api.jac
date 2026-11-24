"""Finds the module that defines the contract's names (main first, then any other project file).

The contract lets the server code live in a second file that main.jac imports. On jac 0.39.2, when
main.jac's client component uses the imported type, that import is placed client-side and
`import from main { Choice }` fails on the server, although the student followed the contract.
"""

import importlib;
import from pathlib { Path }

def find_api -> any {
    names: list[str] = ["main"];
    for p in sorted(Path(".").rglob("*.jac")) {
        parts = list(p.with_suffix("").parts);
        if any([part.startswith(".") or part == "dist" or "." in part for part in parts]) {
            continue;
        }
        name = ".".join(parts);
        if name not in names and name not in ["grader_tests", "grader_api"] {
            names.append(name);
        }
    }
    for name in names {
        try {
            m = importlib.import_module(name);
        } except Exception {
            continue;
        }
        if hasattr(m, "Choice") and hasattr(m, "vote") and hasattr(m, "tally") {
            return m;
        }
    }
    return None;
}

glob API: any = find_api();
