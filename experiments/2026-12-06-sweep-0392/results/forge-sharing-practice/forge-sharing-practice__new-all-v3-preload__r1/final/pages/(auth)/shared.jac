import from "@jac/runtime" { Link }

def:pub SharedPage -> JsxPage {
    <div>
        <h1>Documents Shared With Me</h1>

        <div>
            <p>When someone shares a document with you, it will appear here.</p>
            <p>Share documents with others from the edit page of each document.</p>
        </div>

        <div>
            <strong>How it works:</strong>
            <ol>
                <li>Create or edit a document</li>
                <li>Go to the "Share" section and enter another user's username</li>
                <li>They can now view that specific document from their "Shared with me" section</li>
            </ol>
        </div>

        <Link to="/">
            ← Back to My Documents
        </Link>
    </div>
}
