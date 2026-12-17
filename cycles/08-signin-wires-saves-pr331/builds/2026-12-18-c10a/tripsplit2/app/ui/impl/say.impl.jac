impl said(detail: str) -> str {
    if "incorrect username or password" in detail {
        return "Wrong email or password.";
    }
    if "username or email is taken" in detail {
        return "That email already has an account.";
    }
    return detail;
}
