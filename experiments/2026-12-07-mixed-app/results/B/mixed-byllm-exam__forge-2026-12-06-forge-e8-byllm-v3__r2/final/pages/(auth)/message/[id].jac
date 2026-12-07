import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { Message, get_message, share_message }

def:pub MessagePage -> JsxPage {
    has message: Message | None = None;
    has shareUsername: str = "";
    has shareError: str = "";
    has shareSuccess: str = "";
    has isSharing: bool = False;

    params = useParams();
    messageId: str = params["id"];
    nav = useNavigate();

    can with [messageId] entry { load(); }

    async def load {
        message = await get_message(messageId);
        if message is None {
            nav("/");
        }
    }

    async def doShare(e: FormEvent) {
        e.preventDefault();
        if not shareUsername.strip() {
            shareError = "Please enter a username";
            return;
        }
        isSharing = True;
        shareError = "";
        shareSuccess = "";
        ok: bool = False;
        ok = await share_message(messageId, shareUsername);
        isSharing = False;
        if not ok {
            shareError = "Failed to share. Check the username and try again.";
            return;
        }
        shareSuccess = "Shared with @" + shareUsername;
        shareUsername = "";
    }

    shareButtonText: str = "Share";
    if isSharing { shareButtonText = "Sharing..."; }

    if message is not None {
        m: Message = message;

        view: JsxElement = <div>
            <Link to="/">Back to Inbox</Link>
            <h1>{m.title}</h1>
            <div>Sentiment: <strong>{m.sentiment}</strong></div>
            <h3>Key Points:</h3>
            <ul>
                {[<li key={idx}>{kp}</li> for idx in range(len(m.key_points)) for kp in [m.key_points[idx]]]}
            </ul>
            <h3>Original Message:</h3>
            <div>{m.text}</div>
            <h3>Hand off to teammate:</h3>
            <form onSubmit={doShare}>
                <div>
                    <input
                        type="text"
                        placeholder="Teammate username"
                        value={shareUsername}
                        onChange={lambda (e: ChangeEvent) { shareUsername = e.target.value; shareError = ""; shareSuccess = ""; }}
                    />
                    <button type="submit" disabled={isSharing}>
                        {shareButtonText}
                    </button>
                </div>
                {shareError and <p>{shareError}</p>}
                {shareSuccess and <p>{shareSuccess}</p>}
            </form>
        </div>;
        return view;
    }

    <div>
        <Link to="/">Back to Inbox</Link>
    </div>
}
