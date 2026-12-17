"""The frame around every page: the app's name, and a sign-out button while someone is signed in."""

import from "@jac/runtime" { Link, Outlet, sign_out, signed_in_as }

def:pub layout -> JsxLayout {
    has who: str = "";

    async can with entry {
        who = await signed_in_as();
    }

    async def leave {
        await sign_out();
        window.location.reload();
    }

    return <div class="shell">
        <header class="bar">
            <Link to="/" className="brand">Tripsplit</Link>
            {<button class="ghost" onClick={leave}>Sign out</button> if who != "" else <span></span>}
        </header>
        <main class="page"><Outlet /></main>
    </div>;
}
