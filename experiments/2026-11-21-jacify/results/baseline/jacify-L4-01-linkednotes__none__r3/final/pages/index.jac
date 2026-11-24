"""Root path: always send visitors on to /notes."""

import from "@jac/runtime" { navigate }

def:pub RootRedirect -> JsxPage {
    can with entry {
        navigate("/notes");
    }

    return <div></div>;
}
