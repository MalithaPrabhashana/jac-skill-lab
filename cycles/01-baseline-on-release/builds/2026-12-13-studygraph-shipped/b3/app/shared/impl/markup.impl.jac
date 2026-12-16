impl spans(text: str) -> list[str] {
    made: list[str] = [];
    plain = "";
    at = 0;
    while at < len(text) {
        end = -1;
        if text[at:at + 2] == "**" {
            shut = text.find("**", at + 2);
            if shut > at + 2 {
                end = shut + 2;
            }
        } elif text[at] == "[" {
            shut = text.find("]", at);
            if shut > at + 1 and text[at + 1:shut].isdigit() {
                end = shut + 1;
            }
        }
        if end < 0 {
            plain += text[at];
            at += 1;
            continue;
        }
        if plain {
            made.append(plain);
            plain = "";
        }
        made.append(text[at:end]);
        at = end;
    }
    if plain {
        made.append(plain);
    }
    return made;
}
