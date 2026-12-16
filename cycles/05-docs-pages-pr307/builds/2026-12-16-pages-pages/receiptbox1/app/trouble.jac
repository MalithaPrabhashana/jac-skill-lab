"""Why the model cannot be used, in one line: no key, a wrong key, no network, or a reply that does not fit."""

import os;
import re;

obj ModelTrouble(Exception) {}

def has_key -> bool;
def api_message(text: str) -> str;
def explain(text: str) -> str;
