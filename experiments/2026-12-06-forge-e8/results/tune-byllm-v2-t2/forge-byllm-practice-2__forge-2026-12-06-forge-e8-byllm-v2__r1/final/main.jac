import from "@jac/runtime" { jacSignup, jacLogin, jacLogout, jacIsLoggedIn }
import from store { Message, add_message, list_messages, delete_message }

def MessageLog(messages: list[Message], onDelete: Callable[[str], None]) -> JsxElement {
    <div class="message-log">
        <h2>Message Log</h2>
        {len(messages) == 0 and <p class="empty">No messages triaged yet.</p>}
        <ul>
            {[
                <li key={jid(m)} class="log-item">
                    <div class="log-header">
                        <h3>{m.title}</h3>
                        <span class={f"sentiment sentiment-{m.sentiment}"}>{m.sentiment.upper()}</span>
                    </div>
                    <ul class="bullets">
                        {[<li key={b}>{b}</li> for b in m.bullets]}
                    </ul>
                    <p class="original">{m.original_text}</p>
                    <button class="delete-btn" onClick={lambda { onDelete(jid(m)); }}>Delete</button>
                </li>
                for m in reversed(messages)
            ]}
        </ul>
    </div>
}

def LoginForm(onDone: Callable[[], None]) -> JsxElement {
    has username: str = "";
    has password: str = "";
    has error: str = "";

    async def logIn {
        ok: bool = False;
        ok = await jacLogin(username, password);
        if not ok {
            error = "Login failed";
            return;
        }
        onDone();
    }

    async def signUp {
        res = await jacSignup(username, password);
        if res is None or not res.success {
            error = "Sign up failed";
            return;
        }
        await logIn();
    }

    <div class="login-form">
        <h1>Guest Message Triage</h1>
        <p>Log in to get started.</p>
        <div class="form-group">
            <input placeholder="Username" value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}/>
        </div>
        <div class="form-group">
            <input placeholder="Password" type="password" value={password}
                onChange={lambda (e: ChangeEvent) { password = e.target.value; }}/>
        </div>
        <div class="button-group">
            <button onClick={lambda { signUp(); }} class="btn-primary">Sign Up</button>
            <button onClick={lambda { logIn(); }} class="btn-secondary">Log In</button>
        </div>
        {error and <p class="error">{error}</p>}
    </div>
}

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn();
    has messages: list[Message] = [];
    has messageText: str = "";
    has triageResult: Message | None = None;
    has loading: bool = False;
    has error: str = "";

    can with entry { load(); }

    async def load {
        messages = await list_messages();
    }

    async def handleTriage(e: FormEvent) {
        e.preventDefault();
        if not messageText.strip() {
            error = "Please enter a message";
            return;
        }
        loading = True;
        error = "";
        triageResult = None;

        result: Message | None = None;
        result = await add_message(messageText);
        if result is None {
            error = "Failed to triage message";
            loading = False;
            return;
        }
        triageResult = result;
        messageText = "";
        loading = False;
        await load();
    }

    async def handleDelete(msgId: str) {
        await delete_message(msgId);
        await load();
    }

    if not loggedIn {
        return <LoginForm onDone={lambda { loggedIn = True; }}/>;
    }

    <div class="app-container">
        <div class="header">
            <h1>Guest Message Triage</h1>
            <button onClick={lambda { jacLogout(); loggedIn = False; }} class="logout-btn">Log Out</button>
        </div>

        <div class="triage-section">
            <form onSubmit={handleTriage} class="triage-form">
                <h2>Paste a Guest Message</h2>
                <textarea
                    placeholder="Paste the guest's message here..."
                    value={messageText}
                    onChange={lambda (e: ChangeEvent) { messageText = e.target.value; }}
                    rows={5}/>
                <button type="submit" disabled={loading} class="btn-triage">
                    {loading and "Analyzing..." or "Analyze Message"}
                </button>
            </form>

            {error and <p class="error">{error}</p>}

            {triageResult and
                <div class="result-card">
                    <div class="result-header">
                        <h3>{triageResult.title}</h3>
                        <span class={f"sentiment sentiment-{triageResult.sentiment}"}>{triageResult.sentiment.upper()}</span>
                    </div>
                    <ul class="bullets">
                        {[<li key={b}>{b}</li> for b in triageResult.bullets]}
                    </ul>
                </div>
            }
        </div>

        <MessageLog messages={messages} onDelete={handleDelete}/>

        <style>{"""
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; background: #f5f5f5; }
            .app-container { max-width: 900px; margin: 0 auto; padding: 20px; }
            .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px; padding-bottom: 20px; border-bottom: 2px solid #e0e0e0; }
            .logout-btn { padding: 8px 16px; background: #dc3545; color: white; border: none; border-radius: 4px; cursor: pointer; }
            .logout-btn:hover { background: #c82333; }
            .triage-section { background: white; padding: 25px; border-radius: 8px; margin-bottom: 30px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
            .triage-form { display: flex; flex-direction: column; gap: 15px; }
            .triage-form h2 { font-size: 18px; color: #333; margin-bottom: 10px; }
            textarea { padding: 12px; border: 1px solid #ddd; border-radius: 4px; font-family: monospace; font-size: 14px; resize: vertical; }
            textarea:focus { outline: none; border-color: #007bff; box-shadow: 0 0 0 2px rgba(0,123,255,0.25); }
            .btn-triage { padding: 10px 20px; background: #007bff; color: white; border: none; border-radius: 4px; cursor: pointer; font-size: 16px; }
            .btn-triage:hover:not(:disabled) { background: #0056b3; }
            .btn-triage:disabled { background: #6c757d; cursor: not-allowed; }
            .error { color: #dc3545; padding: 12px; background: #f8d7da; border: 1px solid #f5c6cb; border-radius: 4px; margin-bottom: 15px; }
            .result-card { background: #f0f8ff; padding: 20px; border-radius: 6px; border-left: 4px solid #007bff; margin-top: 20px; }
            .result-header { display: flex; justify-content: space-between; align-items: start; margin-bottom: 15px; gap: 15px; }
            .result-header h3 { font-size: 18px; color: #333; flex: 1; }
            .sentiment { display: inline-block; padding: 6px 12px; border-radius: 4px; font-weight: bold; font-size: 12px; white-space: nowrap; }
            .sentiment-positive { background: #d4edda; color: #155724; }
            .sentiment-negative { background: #f8d7da; color: #721c24; }
            .sentiment-neutral { background: #e2e3e5; color: #383d41; }
            .bullets { margin-left: 20px; line-height: 1.6; }
            .message-log { background: white; padding: 25px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
            .message-log h2 { margin-bottom: 20px; color: #333; }
            .empty { color: #999; font-style: italic; }
            .message-log ul { list-style: none; }
            .log-item { padding: 15px; border: 1px solid #e0e0e0; border-radius: 4px; margin-bottom: 12px; }
            .log-header { display: flex; justify-content: space-between; align-items: start; gap: 15px; margin-bottom: 10px; }
            .log-item h3 { font-size: 16px; color: #333; flex: 1; }
            .log-item .original { font-size: 13px; color: #666; padding: 10px; background: #f9f9f9; border-radius: 3px; margin-top: 10px; }
            .delete-btn { padding: 6px 12px; background: #6c757d; color: white; border: none; border-radius: 3px; cursor: pointer; font-size: 12px; margin-top: 10px; }
            .delete-btn:hover { background: #545b62; }
            .login-form { display: flex; flex-direction: column; align-items: center; justify-content: center; min-height: 100vh; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); }
            .login-form > * { color: white; }
            .login-form h1 { font-size: 32px; margin-bottom: 10px; }
            .login-form > p { font-size: 16px; margin-bottom: 30px; }
            .form-group { margin-bottom: 15px; }
            .form-group input { padding: 12px; width: 300px; border: none; border-radius: 4px; font-size: 14px; }
            .button-group { display: flex; gap: 10px; justify-content: center; }
            .btn-primary, .btn-secondary { padding: 12px 30px; border: none; border-radius: 4px; cursor: pointer; font-size: 16px; }
            .btn-primary { background: white; color: #667eea; font-weight: bold; }
            .btn-primary:hover { background: #f0f0f0; }
            .btn-secondary { background: rgba(255,255,255,0.3); color: white; }
            .btn-secondary:hover { background: rgba(255,255,255,0.5); }
        """}</style>
    </div>
}
