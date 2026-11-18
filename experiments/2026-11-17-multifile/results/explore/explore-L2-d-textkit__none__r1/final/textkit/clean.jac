"""Text cleaning helpers: lowercasing, punctuation stripping, whitespace collapsing."""

import string;

def to_lower(text: str) -> str {
    return text.lower();
}

def strip_punctuation(text: str) -> str {
    keep = [ch for ch in text if ch not in string.punctuation];
    return "".join(keep);
}

def collapse_spaces(text: str) -> str {
    return " ".join(text.split());
}
