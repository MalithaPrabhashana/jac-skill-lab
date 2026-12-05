---
name: jac-sharing
description: Load when a Jac web app needs to share one user's data (a document, post, item) with another specific user by username, or list what other users have shared with the current user.
---

# Sharing data between users (jac 0.39)

Each user's data lives under their own isolated `root`; sharing means opening one node, on the owner's root, to one other root — never writing a list of usernames onto the node.

## Publish the username lookup with `grant`, never `allow_root` on your own root

Username lookup needs a node every root's scan can see, before you know who's looking. Use ambient `grant` (no import) — it opens the node to **everyone**:

```jac
def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    made = root ++> Profile(username=username.strip());
    grant(made, level=AccessLevel.READ);   # visible to every other root's scan
}
```

Do not write `Jac.allow_root(made, UUID(jid(root)), AccessLevel.READ)` here, passing your own root. That grants the profile to the root that already owns it — a no-op, since an owner already has full access to its own nodes — and to no one else. It compiles and runs clean, then `share_doc` always fails with "user not found" for a real user, because no other root's scan can see the profile. `allow_root` is for the one shared node, named to a specific other root already resolved, not for making the profile findable. Verified live: `allow_root(profile, jid(own_root))` makes share return `false`; `grant(profile, level=AccessLevel.READ)` alone makes it return `true` and the target's list pick up the doc.

## Grant the shared node to the other user's root, not a field on it

Resolve the username to a root by scanning granted profiles (no ambient lookup), then write: `Jac.allow_root(node, UUID(jid(target_root)), AccessLevel.READ)`.
Not: `has shared_with: list[str]`, checked by the recipient. The recipient only queries `[root -->]` (their own root); it can never reach a node hanging off the owner's root, no matter what usernames are stored on it.

```jac
import from jaclang { JacRuntime as Jac }
import from uuid { UUID }

def find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username == username { return r; }
        }
    }
    return None;
}

def share_doc(doc_id: str, username: str) -> bool {
    d = find_own_doc(doc_id);                 # the ONE node being shared
    if d is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None { return False; }
    Jac.allow_root(d, UUID(jid(target)), AccessLevel.READ);  # jac:ignore[E1053]
    return True;
}
```

`# jac:ignore[E1053]` is required — `jac check` rejects `AccessLevel` there, though it runs fine. `Jac.disallow_root(node, UUID(jid(target_root)))` revokes one user; don't delete/recreate the node. Grant only the one node looked up by id — looping over everything you own shares your whole collection, not the item picked.

## Listing what's shared with me

Scan every other root and filter by type; add no "is this mine" check — the grant already governs what the traversal returns, so an ungranted node is absent. `[root -->]` never holds another user's node.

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

## Build the list page, not only the detail page

A "shared with me" feature needs both an index page (calling the list function above, linking each item) and a `[id].jac` detail page. A detail page with no index to reach it from leaves the feature with no entry point, even when sharing works server-side.
