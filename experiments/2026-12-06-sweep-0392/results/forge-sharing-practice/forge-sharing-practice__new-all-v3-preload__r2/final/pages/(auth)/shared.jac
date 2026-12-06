import from "@jac/runtime" { Link }
import from store { list_shared_with_me }

def:pub SharedPage -> JsxPage {
    has sharedDocs: list[dict[str, any]] = [];

    can with entry { load(); }

    async def load {
        docs: list[dict[str, any]] = [];
        docs = await list_shared_with_me("current_user");
        sharedDocs = docs;
    }

    <div style={{"maxWidth": "1000px", "margin": "0 auto", "padding": "20px"}}>
        <h1>Documents Shared with Me</h1>

        {len(sharedDocs) > 0 and <div>
            <ul style={{"listStyle": "none", "padding": "0"}}>
                {[
                    <li key={d["id"]} style={{"backgroundColor": "white", "padding": "15px", "marginBottom": "10px", "borderRadius": "8px", "boxShadow": "0 1px 3px rgba(0,0,0,0.1)"}}>
                        <div style={{"marginBottom": "10px"}}>
                            <h3 style={{"margin": "0 0 5px 0"}}>{d["title"]}</h3>
                            <p style={{"margin": "0", "color": "#666", "fontSize": "14px"}}>Shared by: {d["owner"]}</p>
                        </div>
                        <div style={{"backgroundColor": "#f5f5f5", "padding": "10px", "borderRadius": "4px", "marginBottom": "10px", "maxHeight": "200px", "overflowY": "auto", "fontFamily": "monospace", "fontSize": "13px", "whiteSpace": "preWrap", "wordBreak": "breakWord"}}>
                            {d["text"]}
                        </div>
                        <p style={{"margin": "0", "color": "#999", "fontSize": "12px"}}>
                            {len(d["text"])} characters
                        </p>
                    </li>
                    for d in sharedDocs
                ]}
            </ul>
        </div> or <p style={{"color": "#666"}}>No documents have been shared with you yet.</p>}

        <div style={{"marginTop": "20px"}}>
            <Link to="/" style={{"color": "#2196F3", "textDecoration": "none"}}>← Back to My Documents</Link>
        </div>
    </div>
}
