impl valid_email(email: str) -> bool {
    e = email.strip().lower();
    at = e.rfind("@");
    if at < 1 or at == len(e) - 1 or len(e) > 254 {
        return False;
    }
    local = e[:at];
    domain = e[at + 1:];
    if "." not in domain or domain.startswith(".") or domain.endswith(".") {
        return False;
    }
    for ch in domain {
        if not (ch.isalnum() or ch == "." or ch == "-") {
            return False;
        }
    }
    for ch in local {
        if not (ch.isalnum() or ch in "._%+'-") {
            return False;
        }
    }
    return True;
}

impl username_for(email: str) -> str {
    e = email.strip().lower();
    at = e.rfind("@");
    return e[:at] + "~" + e[at + 1:];
}

impl email_of(user: str) -> str {
    at = user.rfind("~");
    if at < 0 {
        return user;
    }
    return user[:at] + "@" + user[at + 1:];
}
