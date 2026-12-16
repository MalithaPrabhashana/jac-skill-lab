def:pub report(lines: list[str]) -> File {
    return File("\n".join(lines).encode("utf-8"), "text/plain");
}

def:pub length_of(page: File) -> int {
    total = 0;
    for piece in page.chunks() {
        total += len(piece);
    }
    return total;
}
