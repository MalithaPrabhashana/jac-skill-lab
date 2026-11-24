import from store {
    create_user, get_user_by_username, verify_session, create_session
}

obj SignupResponse {
    has success: bool,
        message: str,
        user_id: str | None = None;
}

obj LoginResponse {
    has success: bool,
        message: str,
        token: str | None = None,
        user_id: str | None = None;
}

def simple_hash(text: str) -> str {
    result: str = "";
    for c in text {
        result = result + c;
    }
    return result + "_hashed";
}

def:pub signup(username: str, email: str, password: str) -> SignupResponse {
    if not username or not email or not password {
        return SignupResponse(success=False, message="Missing required fields");
    }

    password_hash = simple_hash(password);
    user = create_user(username, email, password_hash);

    if user is None {
        return SignupResponse(success=False, message="Username or email already exists");
    }

    return SignupResponse(success=True, message="Signup successful", user_id=jid(user));
}

def:pub login(username: str, password: str) -> LoginResponse {
    user = get_user_by_username(username);
    if user is None {
        return LoginResponse(success=False, message="User not found");
    }

    password_hash = simple_hash(password);
    if user.password_hash != password_hash {
        return LoginResponse(success=False, message="Invalid password");
    }

    token = jid(user) + "_token_abc123";
    if not create_session(jid(user), token) {
        return LoginResponse(success=False, message="Session creation failed");
    }

    return LoginResponse(success=True, message="Login successful", token=token, user_id=jid(user));
}

def:pub get_current_user(token: str) -> str | None {
    return verify_session(token);
}
