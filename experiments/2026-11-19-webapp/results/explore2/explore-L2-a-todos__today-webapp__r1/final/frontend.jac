"""todos - Client-Side UI Shell.

Shows the sign-up/log-in form until the visitor is authenticated, then
shows their personal to-do list.
"""

import from "@jac/runtime" { jacIsLoggedIn, jacLogout }

import from .components.AuthForm { AuthForm }
import from .components.TodoApp { TodoApp }

def:pub app -> JsxElement {
    has loggedIn: bool = jacIsLoggedIn();

    def handleAuthed {
        loggedIn = True;
    }

    def handleLogout {
        jacLogout();
        loggedIn = False;
    }

    def currentView -> JsxElement {
        if loggedIn {
            return <TodoApp onLogout={handleLogout} />;
        }
        return <AuthForm onAuthed={handleAuthed} />;
    }

    <div
        style={{
            "maxWidth": "480px",
            "margin": "2rem auto",
            "padding": "0 1rem",
            "fontFamily": "system-ui, -apple-system, sans-serif",
            "color": "#1a1a2e"
        }}
    >
        {currentView()}
    </div>
}
