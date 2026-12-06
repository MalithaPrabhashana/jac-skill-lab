import from "@jac/runtime" { useNavigate }

def:pub LoginPage -> JsxPage {
    has username: str = "";
    has isLoggedIn: bool = False;

    nav = useNavigate();

    def proceedAsUser {
        if username.strip() {
            localStorage.setItem("username", username);
            nav("/");
        }
    }

    <>{not isLoggedIn and <div style={{ maxWidth: "400px", margin: "50px auto", paddingTop: "50px" }}>
        <h2>Welcome to Shared Documents</h2>
        <p style={{ color: "#666", marginBottom: "20px" }}>
            For this demo, enter your desired username to get started.
        </p>
        <div style={{ marginBottom: "15px" }}>
            <input
                placeholder="Username"
                value={username}
                onChange={lambda (e: ChangeEvent) { username = e.target.value; }}
                onKeyPress={lambda (e: KeyboardEvent) {
                    if e.key == "Enter" { proceedAsUser(); }
                }}
                style={{ width: "100%", padding: "10px", marginBottom: "10px", boxSizing: "border-box" }}
            />
        </div>
        <button
            onClick={lambda { proceedAsUser(); }}
            style={{
                width: "100%",
                padding: "10px",
                backgroundColor: "#4CAF50",
                color: "white",
                border: "none",
                borderRadius: "4px",
                cursor: "pointer",
                fontSize: "16px"
            }}
        >
            Enter
        </button>
        <p style={{ marginTop: "20px", color: "#999", fontSize: "14px" }}>
            Try usernames like: alice, bob, charlie
        </p>
    </div>}
    {isLoggedIn and <div style={{ padding: "20px", textAlign: "center" }}>
        <p>Redirecting...</p>
    </div>}
    </>
}
