"""Reads blocks of text as separate documents, split on blank lines."""

def split_documents(text: str) -> list[str] {
    blocks = text.strip().split("\n\n");
    return [b.strip() for b in blocks if b.strip() != ""];
}
