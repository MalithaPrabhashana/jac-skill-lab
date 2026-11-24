import from models { User }
import hashlib;

def hash_password(password: str) -> str {
    return hashlib.sha256(password.encode()).hexdigest();
}

def:pub signup(username: str, password: str) -> User | None {
    if not username.strip() or not password.strip() { return None; }
    username_lower = username.lower().strip();
    for u in [root -->][?:User] {
        if u.username.lower() == username_lower {
            return None;
        }
    }
    return root ++> User(username=username_lower, password_hash=hash_password(password));
}

def:pub login(username: str, password: str) -> User | None {
    username_lower = username.lower().strip();
    for u in [root -->][?:User] {
        if u.username.lower() == username_lower {
            if u.password_hash == hash_password(password) {
                return u;
            }
        }
    }
    return None;
}

def:pub get_user(username: str) -> User | None {
    username_lower = username.lower().strip();
    for u in [root -->][?:User] {
        if u.username.lower() == username_lower {
            return u;
        }
    }
    return None;
}
