import from store { Entry, add_entry, list_entries, remove_entry }

def:pub app -> JsxElement {
    has username: str = "",
        password: str = "",
        text: str = "";

    <div style={dict(fontFamily="sans-serif", maxWidth="600px", margin="20px auto", padding="20px")}>
        <h1>📔 My Journal</h1>
        <p>Log in with any username/password combination. Your entries are saved to your personal journal.</p>

        <div style={dict(marginBottom="30px", padding="15px", backgroundColor="#f5f5f5", borderRadius="8px")}>
            <h3>Your Draft</h3>
            <textarea placeholder="Write your thoughts here..." value={text}
                onChange={lambda (e: ChangeEvent) { text = e.target.value; }}
                style={dict(width="100%", height="150px", padding="10px", fontFamily="sans-serif", fontSize="14px", boxSizing="border-box", border="1px solid #ddd", borderRadius="4px")}/>
            <div style={dict(marginTop="10px")}>
                <button style={dict(padding="10px 20px", backgroundColor="#4CAF50", color="white", border="none", borderRadius="4px", cursor="pointer", fontSize="14px")}>Save Entry</button>
            </div>
            <p style={dict(fontSize="12px", color="#666", marginTop="10px")}>💡 Your draft is preserved while you edit this page</p>
        </div>

        <div>
            <h3>Past Entries</h3>
            <p style={dict(color="#999", fontStyle="italic")}>Entries will appear here (login required to access)</p>
        </div>
    </div>
}
