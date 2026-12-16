impl text_of_bytes(data: bytes) -> str {
    try {
        return data.decode("utf-8");
    } except UnicodeDecodeError {
        return data.decode("latin-1");
    }
}

impl pdf_text(data: bytes) -> str {
    pyio = importlib.import_module("io");
    doc = PdfReader(pyio.BytesIO(data));
    pages: list[str] = [];
    count = 0;
    for p in doc.pages {
        count += 1;
        got = p.extract_text();
        piece: str = str(got) if got is not None else "";
        if piece.strip() != "" {
            pages.append(f"[Page {count}]\n" + piece.strip());
        }
    }
    return "\n\n".join(pages);
}
