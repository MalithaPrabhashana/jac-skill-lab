"""Implementations for the Todo App frontend component."""

impl app.checkAuth -> None {
    isLoggedIn = jacIsLoggedIn();
    if isLoggedIn {
        await loadTodos();
    }
    checkingAuth = False;
}

impl app.loadTodos -> None {
    result = root spawn ListTodos();
    todos = result.reports;
}

impl app.addTodo(e: FormEvent) -> None {
    e.preventDefault();
    title = newTitle.strip();
    if not title {
        titleError = "Title is required";
        return;
    }
    result = root spawn AddTodo(title=title);
    todos = todos + [result.reports[0]];
    newTitle = "";
    titleError = "";
}

impl app.toggleTodo(id: str) -> None {
    result = root spawn ToggleTodo(id=id);
    updated = result.reports[0];
    todos = [(updated if t.id == id else t) for t in todos];
}

impl app.deleteTodo(id: str) -> None {
    root spawn DeleteTodo(id=id);
    todos = [t for t in todos if t.id != id];
}

impl app.handleLogin -> None {
    authError = "";
    if not authUsername.strip() or not authPassword {
        authError = "Please fill in all fields";
        return;
    }
    authLoading = True;
    success = await jacLogin(authUsername, authPassword);
    authLoading = False;
    if success {
        isLoggedIn = True;
        authUsername = "";
        authPassword = "";
        await loadTodos();
    } else {
        authError = "Invalid username or password";
    }
}

impl app.handleSignup -> None {
    authError = "";
    if not authUsername.strip() or not authPassword {
        authError = "Please fill in all fields";
        return;
    }
    if len(authPassword) < 4 {
        authError = "Password must be at least 4 characters";
        return;
    }
    authLoading = True;
    result = await jacSignup(authUsername, authPassword);
    if not result.success {
        authLoading = False;
        authError = result.error if result.error else "Signup failed";
        return;
    }
    success = await jacLogin(authUsername, authPassword);
    authLoading = False;
    if success {
        isLoggedIn = True;
        authUsername = "";
        authPassword = "";
        await loadTodos();
    } else {
        authError = "Account created - please log in";
    }
}

impl app.handleLogout -> None {
    jacLogout();
    isLoggedIn = False;
    todos = [];
    newTitle = "";
    titleError = "";
    filter = "all";
    authUsername = "";
    authPassword = "";
    authError = "";
}

impl app.handleAuthSubmit(e: FormEvent) -> None {
    e.preventDefault();
    if isSignup {
        await handleSignup();
    } else {
        await handleLogin();
    }
}
