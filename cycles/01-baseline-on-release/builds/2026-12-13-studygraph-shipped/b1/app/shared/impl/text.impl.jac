impl split_text(text: str, most: int) -> list[str] {
    parts: list[str] = [];
    held = "";
    for paragraph in text.split("\n\n") {
        rest = paragraph.strip();
        while len(rest) > most {
            if held != "" {
                parts.append(held);
                held = "";
            }
            cut = max(rest.rfind(" ", 0, most), rest.rfind("\n", 0, most));
            at = cut if cut > most // 2 else most;
            parts.append(rest[:at].strip());
            rest = rest[at:].strip();
        }
        if rest == "" {
            continue;
        }
        if held != "" and len(held) + len(rest) + 2 > most {
            parts.append(held);
            held = "";
        }
        held = held + "\n\n" + rest if held != "" else rest;
    }
    if held != "" {
        parts.append(held);
    }
    return parts;
}
