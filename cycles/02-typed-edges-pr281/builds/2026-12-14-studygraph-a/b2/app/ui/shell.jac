"""The frame around a signed-in student's screens: the course sidebar, the course header and its tabs."""

import from "@jac/runtime" { Link, RemoteError, navigate, sign_out, signed_in_name }

glob TABS: list[list[str]] = [
    ["notes", "Notes"],
    ["map", "Concept Map"],
    ["quiz", "Quiz"],
    ["tutor", "Tutor"],
    ["progress", "Progress"],
];

def Shell(activeId: str, activeTab: str, children: any) -> JsxElement;
