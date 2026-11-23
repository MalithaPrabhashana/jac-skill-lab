"""Joins class names, skipping any that are empty or None."""
def:pub cn(*inputs: any) -> str {
    parts = [p for p in inputs if p];
    return " ".join(parts);
}
