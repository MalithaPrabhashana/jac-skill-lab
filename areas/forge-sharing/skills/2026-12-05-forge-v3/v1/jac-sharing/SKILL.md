---
name: jac-sharing
description: Load when a Jac web app needs to share one user's data (a document, post, item) with another specific user by username, or list what other users have shared with the current user.
---

# Sharing data between users (jac 0.39)

Each user's data lives under their own isolated `root`; sharing means opening one node, on that owner's root, to one other root. It is never done by writing a list of usernames onto the node.

## Grant the node to the other user's root, not a field on it

Write: resolve the target root, then `Jac.allow_root(node, UUID(jid(target_root)), AccessLevel.READ)`.
Not: `has shared_with: list[str]` on the node, checked by the recipient. The recipient's own code only ever queries `[root -->]` (their own root); it can never reach a node still hanging off the owner's root, no matter what usernames are stored on it. The share call then reports success while the recipient permanently sees nothing.

```jac
import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

def share_doc(doc_id: str, username: str) -> bool {
    d = find_own_doc(doc_id);                 # the ONE node being shared
    if d is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None { return False; }
    Jac.allow_root(d, UUID(jid(target)), AccessLevel.READ);  # jac:ignore[E1053]
    return True;
}
```

`# jac:ignore[E1053]` is required on that line — `jac check` rejects passing `AccessLevel` there even though it runs correctly. `Jac.disallow_root(node, UUID(jid(target_root)))` revokes one user; don't delete/recreate the node to unshare.

Grant only the single node just looked up by id. Looping over every node you own and granting all of them "while you're at it" shares your entire collection with that one user, not the one item picked.

## Resolving a username to a root

There is no ambient username→root lookup. On first login, create a small node (e.g. `Profile { has username: str; }`) under the user's own root and `grant(it, level=AccessLevel.READ)` right away. Without that `grant`, no other root's scan can see the Profile node at all, so sharing can never find the target username and silently fails as "user not found" even though the account exists.

```jac
def find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username == username { return r; }
        }
    }
    return None;
}
```

## Listing what's shared with me

Scan every other root and filter by type; do not add any extra "is this really mine to see" check — the access grant already governs what that traversal returns, so a node you were never granted is simply absent from the result.

```jac
def shared_with_me -> list[DocSummary] {
    result: list[DocSummary] = [];
    for r in allroots() {
        if jid(r) == jid(root) { continue; }
        for d in [r -->][?:Doc] {
            result.append(DocSummary(id=jid(d), title=d.title));
        }
    }
    return result;
}
```

Reading from `[root -->]` "to also catch the shared ones" does not work: your own root never holds another user's node.

## Build the list page, not only the detail page

A "shared with me" feature needs both an index page (calls the list function above and links each item) and a `[id].jac` detail page. A detail page with no index page to reach it from leaves the feature with no visible entry point, even when the server-side sharing works correctly.
