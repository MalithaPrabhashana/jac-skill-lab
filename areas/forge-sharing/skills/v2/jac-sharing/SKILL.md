---
name: jac-sharing
description: Load when the app lets one user share an item (document, note, list, task...) with another specific user by username, or shows a "shared with me" list of what other users shared with you. Per-user root isolation blocks both of these by default - ordinary CRUD on your own root cannot reach another user's item or list what was shared with you, no matter how you model it; this needs grant/allow_root/allroots (also load jac-sv-multi-user for those).
---

# Sharing one item with another user, by username (jac 0.39)

Sharing is a cross-root grant, never something you can build out of your own data alone.
`jac-sv-multi-user` covers `grant`/`Jac.allow_root`/`allroots()`/`AccessLevel`; this skill covers
turning a typed username into a target root, sharing exactly one item read-only, and building
"shared with me" so it actually shows the item.

## Resolve a username to a root

`root` carries no username, but `Jac.allow_root` needs the target's root id. Store a profile under
each user's own root right after login/signup, and search it with `allroots()`:

```jac
node Profile { has username: str; }

def:protect ensure_profile(username: str) -> None {
    if len([root -->][?:Profile]) > 0 { return; }
    made = root ++> Profile(username=username.strip());
    grant(made, level=AccessLevel.READ);
}

def find_root_by_username(username: str) -> Root | None {
    for r in allroots() {
        for p in [r -->][?:Profile] {
            if p.username == username { return r; }
        }
    }
    return None;
}
```

Call `ensure_profile(username)` right after signup/login succeed, where the typed username is
already on hand - there is nowhere else to read it back from later. Grant the `Profile` itself
(READ) so other users' lookups can see it.

## Share exactly the one item, read-only, to exactly the one user

```jac
def:protect share_doc(doc_id: str, username: str) -> bool {
    d = find_own_doc(doc_id);                                   # the ONE doc, not a loop
    if d is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None or jid(target) == jid(root) { return False; }
    Jac.allow_root(d, UUID(jid(target)), AccessLevel.READ);  # jac:ignore[E1053]
    return True;
}
```

Use `Jac.allow_root(d, target_root, ...)`, never bare `grant(d, ...)` - `grant` opens the item to
every logged-in user, not just the one typed in. Looping over `[root -->][?:Doc]` instead of the
one matched `d` shares every item you own, not just the one picked - it passes a quick look (the
share "works") but leaks everything else. Reject your own username and one that doesn't resolve -
both return `False`, and show that on the page. `AccessLevel.READ` matches "share so they can
read it"; `WRITE` lets them edit your document.

## "Shared with me" is a scan, not anything stored under your own root

Nothing you create under your own root solves this - not a `shared_with: list[str]` field, not a
new `Share`/`DocumentShare` node, not a copy of the title/text into a tracking node. Whatever you
write with `root ++> X` or `doc ++> X` still hangs off YOUR root, and the recipient's own
`[root -->]` never crosses into it, granted or not - a node is reachable by traversing out from a
root, and the recipient's traversal starts at theirs, not yours. There is no shortcut around
scanning every root:

```jac
def:protect shared_with_me() -> list[DocSummary] {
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

Build an actual "Shared with me" page and route that calls this - a working share action with no
page to see the result on still fails the feature, and so does a page that only re-checks the
caller's own `[root -->]` (that list is always empty for anything shared, by design). Fetch a
single shared item with the same `allroots()` scan (never the owner-only lookup used for "my
documents"), and show it read-only: the grant is READ, so a save there silently fails. Test with
three users: the owner, the one it was shared with, and an unrelated third user whose "shared with
me" must stay empty.
