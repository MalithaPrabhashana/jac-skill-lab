"""The home page: the sign-in form for a visitor, and for a signed-in person the name they are signed in as."""

import from "@jac/runtime" { signed_in_as }

def:pub page -> JsxPage {
    has who: str = "";

    async can with entry {
        who = await signed_in_as();
    }

    return <section class="card">
        {<p>Signed in as {who}.</p> if who != "" else <SignIn />}
    </section>;
}
