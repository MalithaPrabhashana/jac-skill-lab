import from store {
    User, Document, SharedWith,
    get_user, create_user, verify_password,
    list_user_documents, get_document, create_document,
    update_document, delete_document, share_document,
    list_shared_with_me, can_access_document, get_document_owner
}

def:pub app -> JsxElement {
    has user: User | None = None,
        page: str = "login",
        documents: list[Document] = [],
        shared_docs: list[tuple[Document, User]] = [],
        current_doc: Document | None = None,
        doc_title: str = "",
        doc_text: str = "",
        error: str = "",
        success: str = "",
        share_username: str = "",
        loading: bool = False;

    can with entry { user = None; }

    async def on_login(username: str, password: str) {
        loading = True;
        error = "";
        success = "";
        u = await get_user(username);
        if u is None {
            error = "User not found";
            loading = False;
            return;
        }
        valid = await verify_password(u, password);
        if not valid {
            error = "Invalid password";
            loading = False;
            return;
        }
        user = u;
        page = "documents";
        await load_documents();
        loading = False;
    }

    async def on_signup(username: str, password: str, confirm: str) {
        loading = True;
        error = "";
        success = "";

        if not username or not password or not confirm {
            error = "All fields required";
            loading = False;
            return;
        }

        if password != confirm {
            error = "Passwords do not match";
            loading = False;
            return;
        }

        if len(password) < 6 {
            error = "Password must be at least 6 characters";
            loading = False;
            return;
        }

        u = await create_user(username, password);
        if u is None {
            error = "Username already exists";
            loading = False;
            return;
        }

        user = u;
        page = "documents";
        await load_documents();
        loading = False;
    }

    async def load_documents {
        if user is None { return; }
        documents = await list_user_documents(user);
        shared_docs = await list_shared_with_me(user);
    }

    async def on_new_document {
        current_doc = None;
        doc_title = "";
        doc_text = "";
        page = "editor";
    }

    async def on_open_document(doc_id: str) {
        d = await get_document(doc_id);
        if d is None {
            error = "Document not found";
            return;
        }

        if user is None { return; }
        can_access = await can_access_document(user, d);
        if not can_access {
            error = "You do not have access to this document";
            return;
        }

        current_doc = d;
        doc_title = d.title;
        doc_text = d.text;
        page = "editor";
    }

    async def on_save_document {
        error = "";
        success = "";

        if not doc_title.strip() {
            error = "Title is required";
            return;
        }

        if current_doc is None {
            if user is None { return; }
            d = await create_document(user, doc_title, doc_text);
            if d is None {
                error = "Failed to create document";
                return;
            }
            success = "Document created";
        } else {
            await update_document(current_doc, doc_title, doc_text);
            success = "Document saved";
        }

        await load_documents();
        page = "documents";
    }

    async def on_delete_document(doc_id: str) {
        if user is None { return; }
        result = await delete_document(doc_id, user);
        if result {
            success = "Document deleted";
            await load_documents();
        } else {
            error = "Failed to delete document";
        }
    }

    async def on_share_document(doc_id: str) {
        error = "";
        success = "";

        if not share_username.strip() {
            error = "Username is required";
            return;
        }

        d = await get_document(doc_id);
        if d is None {
            error = "Document not found";
            return;
        }

        share_user = await get_user(share_username);
        if share_user is None {
            error = "User not found";
            return;
        }

        if share_user == user {
            error = "Cannot share with yourself";
            return;
        }

        result = await share_document(d, share_user);
        if result {
            success = "Document shared!";
            share_username = "";
        } else {
            error = "Document already shared with this user";
        }
    }

    async def on_logout {
        user = None;
        page = "login";
        documents = [];
        shared_docs = [];
        current_doc = None;
        doc_title = "";
        doc_text = "";
        error = "";
        success = "";
    }

    if page == "login" {
        return <div style={{"maxWidth": "400px", "margin": "50px auto", "fontFamily": "sans-serif"}}>
            <h1>Documents App</h1>
            <LoginForm on_login={on_login} on_signup={on_signup} error={error} loading={loading}/>
        </div>;
    }
    if page == "documents" {
        return <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "20px", "fontFamily": "sans-serif"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <h1>My Documents</h1>
                <div>
                    <span style={{"marginRight": "15px"}}>Logged in as: <strong>{user.username if user else ""}</strong></span>
                    <button onClick={lambda { on_logout(); }} style={{"padding": "8px 16px"}}>Logout</button>
                </div>
            </div>

            {error and <div style={{"color": "red", "padding": "10px", "backgroundColor": "#ffe0e0", "borderRadius": "4px"}}>{error}</div>}
            {success and <div style={{"color": "green", "padding": "10px", "backgroundColor": "#e0ffe0", "borderRadius": "4px"}}>{success}</div>}

            <button onClick={on_new_document} style={{"padding": "10px 20px", "marginTop": "20px", "marginBottom": "20px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>
                + New Document
            </button>

            <div>
                <h2>Your Documents</h2>
                {len(documents) == 0 and <p>No documents yet. Create one to get started!</p>}
                <ul style={{"listStyle": "none", "padding": "0"}}>
                    {[
                        <li key={jid(d)} style={{"padding": "10px", "borderBottom": "1px solid #ddd"}}>
                            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                                <div>
                                    <strong style={{"cursor": "pointer", "color": "#007bff"}} onClick={lambda { on_open_document(jid(d)); }}>
                                        {d.title}
                                    </strong>
                                    <div style={{"fontSize": "0.9em", "color": "#666"}}>{d.text[0:50]}{("..." if len(d.text) > 50 else "")}</div>
                                </div>
                                <div>
                                    <button onClick={lambda { on_open_document(jid(d)); }} style={{"marginRight": "10px", "padding": "6px 12px"}}>Edit</button>
                                    <button onClick={lambda { on_delete_document(jid(d)); }} style={{"padding": "6px 12px", "backgroundColor": "#dc3545", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Delete</button>
                                </div>
                            </div>
                            <div style={{"marginTop": "10px"}}>
                                <input type="text" placeholder="Username to share with" value={share_username} onChange={lambda (e: any) { share_username = e.target.value; }} style={{"padding": "6px", "marginRight": "5px", "width": "150px"}}/>
                                <button onClick={lambda { on_share_document(jid(d)); }} style={{"padding": "6px 12px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer"}}>Share</button>
                            </div>
                        </li>
                        for d in documents
                    ]}
                </ul>
            </div>

            {len(shared_docs) > 0 and <div style={{"marginTop": "30px"}}>
                <h2>Shared with Me</h2>
                <ul style={{"listStyle": "none", "padding": "0"}}>
                    {[
                        <li key={jid(doc)} style={{"padding": "10px", "borderBottom": "1px solid #ddd"}}>
                            <div>
                                <strong style={{"cursor": "pointer", "color": "#007bff"}} onClick={lambda { on_open_document(jid(doc)); }}>
                                    {doc.title}
                                </strong>
                                <div style={{"fontSize": "0.9em", "color": "#666"}}>Shared by: {owner.username}</div>
                                <div style={{"fontSize": "0.9em", "color": "#666"}}>{doc.text[0:50]}{("..." if len(doc.text) > 50 else "")}</div>
                            </div>
                            <button onClick={lambda { on_open_document(jid(doc)); }} style={{"marginTop": "10px", "padding": "6px 12px"}}>View</button>
                        </li>
                        for (doc, owner) in shared_docs
                    ]}
                </ul>
            </div>}
        </div>;
    }
    if page == "editor" {
        return <div style={{"maxWidth": "900px", "margin": "0 auto", "padding": "20px", "fontFamily": "sans-serif"}}>
            <div style={{"display": "flex", "justifyContent": "space-between", "alignItems": "center"}}>
                <h1>{current_doc.title if current_doc else "New Document"}</h1>
                <button onClick={lambda { page = "documents"; }} style={{"padding": "8px 16px"}}>Back to Documents</button>
            </div>

            {error and <div style={{"color": "red", "padding": "10px", "backgroundColor": "#ffe0e0", "borderRadius": "4px"}}>{error}</div>}
            {success and <div style={{"color": "green", "padding": "10px", "backgroundColor": "#e0ffe0", "borderRadius": "4px"}}>{success}</div>}

            <div style={{"marginTop": "20px"}}>
                <label style={{"display": "block", "marginBottom": "10px"}}>
                    Title:
                    <input type="text" value={doc_title} onChange={lambda (e: any) { doc_title = e.target.value; }} style={{"display": "block", "width": "100%", "padding": "10px", "marginTop": "5px", "fontSize": "16px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}}/>
                </label>

                <label style={{"display": "block", "marginBottom": "20px"}}>
                    Content:
                    <textarea value={doc_text} onChange={lambda (e: any) { doc_text = e.target.value; }} style={{"display": "block", "width": "100%", "minHeight": "400px", "padding": "10px", "marginTop": "5px", "fontSize": "16px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box", "fontFamily": "monospace"}}/>
                </label>

                <button onClick={on_save_document} style={{"padding": "10px 20px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px"}}>Save Document</button>
            </div>
        </div>;
    }

    return <div>Unknown page</div>;
}

def:priv LoginForm(on_login: Callable[[str, str], None], on_signup: Callable[[str, str, str], None], error: str, loading: bool) -> JsxElement {
    has username: str = "",
        password: str = "",
        confirm: str = "",
        is_signup: bool = False;

    async def handle_login(e: any) {
        e.preventDefault();
        await on_login(username, password);
        username = "";
        password = "";
    }

    async def handle_signup(e: any) {
        e.preventDefault();
        await on_signup(username, password, confirm);
        username = "";
        password = "";
        confirm = "";
    }

    if is_signup {
        return <div>
            {error and <div style={{"color": "red", "padding": "10px", "backgroundColor": "#ffe0e0", "borderRadius": "4px", "marginBottom": "20px"}}>{error}</div>}

            <form onSubmit={handle_signup}>
                <div style={{"marginBottom": "15px"}}>
                    <label style={{"display": "block", "marginBottom": "5px"}}>Username:</label>
                    <input type="text" value={username} onChange={lambda (e: any) { username = e.target.value; }} style={{"width": "100%", "padding": "8px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}} disabled={loading}/>
                </div>

                <div style={{"marginBottom": "15px"}}>
                    <label style={{"display": "block", "marginBottom": "5px"}}>Password:</label>
                    <input type="password" value={password} onChange={lambda (e: any) { password = e.target.value; }} style={{"width": "100%", "padding": "8px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}} disabled={loading}/>
                </div>

                <div style={{"marginBottom": "20px"}}>
                    <label style={{"display": "block", "marginBottom": "5px"}}>Confirm Password:</label>
                    <input type="password" value={confirm} onChange={lambda (e: any) { confirm = e.target.value; }} style={{"width": "100%", "padding": "8px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}} disabled={loading}/>
                </div>

                <button type="submit" style={{"width": "100%", "padding": "10px", "backgroundColor": "#28a745", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px", "marginBottom": "10px"}} disabled={loading}>
                    {loading and "Loading..." or "Sign Up"}
                </button>
            </form>

            <div style={{"textAlign": "center"}}>
                <button onClick={lambda { is_signup = False; }} style={{"backgroundColor": "transparent", "border": "none", "color": "#007bff", "cursor": "pointer", "textDecoration": "underline", "fontSize": "14px"}}>
                    Already have an account? Login
                </button>
            </div>
        </div>;
    }

    return <div>
        {error and <div style={{"color": "red", "padding": "10px", "backgroundColor": "#ffe0e0", "borderRadius": "4px", "marginBottom": "20px"}}>{error}</div>}

        <form onSubmit={handle_login}>
            <div style={{"marginBottom": "15px"}}>
                <label style={{"display": "block", "marginBottom": "5px"}}>Username:</label>
                <input type="text" value={username} onChange={lambda (e: any) { username = e.target.value; }} style={{"width": "100%", "padding": "8px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}} disabled={loading}/>
            </div>

            <div style={{"marginBottom": "20px"}}>
                <label style={{"display": "block", "marginBottom": "5px"}}>Password:</label>
                <input type="password" value={password} onChange={lambda (e: any) { password = e.target.value; }} style={{"width": "100%", "padding": "8px", "border": "1px solid #ccc", "borderRadius": "4px", "boxSizing": "border-box"}} disabled={loading}/>
            </div>

            <button type="submit" style={{"width": "100%", "padding": "10px", "backgroundColor": "#007bff", "color": "white", "border": "none", "borderRadius": "4px", "cursor": "pointer", "fontSize": "16px", "marginBottom": "10px"}} disabled={loading}>
                {loading and "Loading..." or "Login"}
            </button>
        </form>

        <div style={{"textAlign": "center"}}>
            <button onClick={lambda { is_signup = True; }} style={{"backgroundColor": "transparent", "border": "none", "color": "#007bff", "cursor": "pointer", "textDecoration": "underline", "fontSize": "14px"}}>
                Need an account? Sign up
            </button>
        </div>
    </div>;
}
