import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Message, get_message, assign_message }

def:pub MessagePage -> JsxPage {
    has message: Message | None = None;
    has teammate: str = "";
    has assigned: bool = False;
    has error: str = "";
    has assigning: bool = False;

    params = useParams();
    messageId: str = params["id"];
    nav = useNavigate();

    can with [messageId] entry {
        load();
    }

    async def load {
        message = await get_message(messageId);
        assigned = False;
    }

    async def handOff(e: FormEvent) {
        e.preventDefault();
        if not teammate.strip() {
            error = "Please enter a teammate username";
            return;
        }
        assigning = True;
        error = "";
        success: bool = False;
        success = await assign_message(messageId, teammate.strip());
        assigning = False;
        if not success {
            error = "Failed to assign message";
            return;
        }
        assigned = True;
        teammate = "";
    }

    if message is None {
        return <div><p>Message not found.</p></div>;
    }

    <div>
        <Link to="/" style={dict(marginBottom="20px", display="block")}>← Back to Inbox</Link>

        <div style={dict(border="1px solid #ddd", padding="20px", borderRadius="8px", marginBottom="30px")}>
            <h1>{message.title}</h1>
            <p style={dict(marginBottom="10px")}><strong>Tone:</strong> {message.tone}</p>

            <h3>Key Points:</h3>
            <ul>
                {[
                    <li>{bullet}</li>
                    for bullet in message.bullets
                ]}
            </ul>

            <h3 style={dict(marginTop="20px")}>Full Message:</h3>
            <p style={dict(whiteSpace="pre-wrap", backgroundColor="#f5f5f5", padding="10px", borderRadius="4px")}>
                {message.text}
            </p>
        </div>

        <div style={dict(border="1px solid #0066cc", padding="20px", borderRadius="8px", backgroundColor="#f0f8ff")}>
            <h3>Hand Off to Teammate</h3>
            {assigned and <p style={dict(color="green", marginBottom="10px")}>✓ Assigned to {teammate}</p>}
            {not assigned and <form onSubmit={handOff}>
                <div style={dict(marginBottom="15px")}>
                    <label>Teammate username: </label>
                    <input type="text" value={teammate}
                        onChange={lambda (e: ChangeEvent) { teammate = e.target.value; }}
                        placeholder="Enter username"
                        style={dict(marginLeft="10px", padding="8px")}/>
                </div>
                <button type="submit" disabled={assigning}
                    style={dict(padding="10px 20px")}>
                    {assigning and "Assigning..." or "Assign Message"}
                </button>
            </form>}
            {error and <p style={dict(color="red", marginTop="10px")}>{error}</p>}
        </div>
    </div>
}
