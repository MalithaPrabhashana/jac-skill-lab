impl username_for(email: str) -> str {
    address = email.strip().lower();
    if address.count("@") != 1 or address.startswith("@") or address.endswith("@") {
        return "";
    }
    name = address.replace("@", "_at_");
    kept = "".join([c if (c.isascii() and c.isalnum()) or c in "._-" else "-" for c in name]);
    if not kept[0].isalnum() {
        kept = "u-" + kept;
    }
    if len(kept) > 80 {
        return "";
    }
    return kept;
}

impl shown_as(username: str) -> str {
    return username.replace("_at_", "@");
}
