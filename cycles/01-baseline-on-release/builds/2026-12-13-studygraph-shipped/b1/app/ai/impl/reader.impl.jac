impl pdf_text(data: bytes) -> str {
    try {
        pages = PdfReader(io.BytesIO(data)).pages;
        texts: list[str] = [];
        for page in pages {
            texts.append(str(page.extract_text()).strip());
        }
        return "\n\n".join([t for t in texts if t != ""]);
    } except Exception as e {
        raise UnreadableNote(
            "This PDF couldn't be opened. It may be damaged or locked with a password."
        );
    }
}

impl read_note_file(file: File) -> str {
    if file.ctype.startswith("text/") {
        written = file.read().decode("utf-8", errors="replace").strip();
    } elif file.ctype == "application/pdf" {
        written = pdf_text(file.read());
        if len(written) < 200 {
            written = read_scan(file);
        }
    } else {
        written = read_scan(file);
    }
    if written == "" {
        raise UnreadableNote("This file is empty.");
    }
    return written;
}

impl read_scan(file: File) -> str {
    seen = transcribe(file);
    if not seen.readable or seen.text.strip() == "" {
        raise UnreadableNote("No readable notes were found here. Try a sharper, brighter photo.");
    }
    return seen.text.strip();
}
