"""Linked notes - Entry Point.

Pulls `store` and `ai` into the server's module graph so their endpoints
are served, and wraps every page (routed from `pages/`) with a persistent
shell that shows a Log out button once signed in.
"""

import from store {
    NoteSummary, NoteView, add_note, list_notes, get_note, delete_note, link,
    unlink, related
}
import from ai { Insight, note_insight, ask, find_notes }

import from "@jac/runtime" { jacIsLoggedIn, jacLogout, navigate, useRouter }

def:pub app(children: any) -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn();

    router = useRouter();

    can with [router["pathname"]] entry {
        loggedIn = jacIsLoggedIn();
    }

    return
        <div>
            {(
                <nav>
                    <button
                        onClick={lambda {
                            jacLogout();
                            loggedIn = False;
                            navigate("/login");
                        }}
                    >
                        Log out
                    </button>
                </nav>
            ) if loggedIn else None}
            {children}
        </div>;
}
