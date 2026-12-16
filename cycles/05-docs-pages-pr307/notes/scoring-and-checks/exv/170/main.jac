"""Greets whoever is named on the command line."""
import sys;

glob greeting: str = "hello";

"""The greeting for one name."""
def greet(name: str) -> str {
    return f"{greeting}, {name}";
}

with entry {
    for n in sys.argv[1:] or ["world"] {
        print(greet(n));
    }
}
