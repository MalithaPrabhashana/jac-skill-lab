"""Linked notes - Entry point. Combines the server-side notes/AI API with the
client-side UI. File-based routing in pages/ supplies the pages themselves;
this module's `app` is the shared shell every page renders inside of."""

import from store {
    NoteSummary,
    NoteView,
    add_note,
    list_notes,
    get_note,
    delete_note,
    link,
    unlink,
    related
}
import from ai { Insight, note_insight, ask, find_notes }
import from jaclang.client.client_runtime { jacIsLoggedIn, jacLogout, navigate }

def:pub app(children: any) -> JsxElement {
    loggedIn = jacIsLoggedIn();

    <div>
        {(
            <nav>
                <button
                    onClick={lambda () {
                        jacLogout();
                        navigate("/login");
                    }}
                >
                    Log out
                </button>
            </nav>
        ) if loggedIn else None}
        {children}
    </div>
}
