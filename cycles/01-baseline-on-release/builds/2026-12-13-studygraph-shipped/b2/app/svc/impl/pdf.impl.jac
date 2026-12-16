impl pdf_text(data: bytes, on_page: Callable[[int, int], None]) -> str {
    pages: list[str] = [];
    try {
        pyio = importlib.import_module("io");
        reader = PdfReader(pyio.BytesIO(data));
        if reader.is_encrypted {
            raise PdfProblem(
                "This PDF is password protected. Save a copy without the password and upload that."
            );
        }
        total = len(reader.pages);
        for i in range(total) {
            on_page(i + 1, total);
            text = str(reader.pages[i].extract_text());
            pages.append(text.strip());
        }
    } except PdfProblem as e {
        raise e;
    } except Exception as e {
        print("pdf:", type(e).__name__, e);
        raise PdfProblem("This PDF could not be opened. It may be damaged.");
    }
    return "\n\n".join([p for p in pages if p != ""]);
}

impl pdf_parts(data: bytes, size: int) -> list[bytes] {
    made: list[bytes] = [];
    try {
        pyio = importlib.import_module("io");
        reader = PdfReader(pyio.BytesIO(data));
        total = len(reader.pages);
        for start in range(0, total, size) {
            writer = PdfWriter();
            for i in range(start, min(start + size, total)) {
                writer.add_page(reader.pages[i]);
            }
            out = pyio.BytesIO();
            writer.write(out);
            part: bytes = out.getvalue();
            made.append(part);
        }
    } except Exception as e {
        print("pdf:", type(e).__name__, e);
        raise PdfProblem("This PDF could not be opened. It may be damaged.");
    }
    return made;
}
