import string;

def to_lower(text: str) -> str {
    return text.lower();
}

def strip_punctuation(text: str) -> str {
    return "".join([ch for ch in text if ch not in string.punctuation]);
}

def collapse_spaces(text: str) -> str {
    return " ".join(text.split());
}

def clean_text(text: str) -> str {
    return collapse_spaces(strip_punctuation(to_lower(text)));
}
