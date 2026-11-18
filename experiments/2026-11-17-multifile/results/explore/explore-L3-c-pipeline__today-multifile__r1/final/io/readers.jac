def split_documents(text: str) -> list[str] {
    blocks: list[str] = text.split("\n\n");
    docs: list[str] = [];
    for block in blocks {
        stripped: str = block.strip();
        if stripped {
            docs.append(stripped);
        }
    }
    return docs;
}
