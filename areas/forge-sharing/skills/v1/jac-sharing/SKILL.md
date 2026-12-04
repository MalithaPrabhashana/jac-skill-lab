---
name: jac-sharing
description: Load when a user wants to share one item (a document, note, list, task...) with another specific user by username, or see what other users have shared with them ("shared with me"). Also load jac-sv-multi-user for grant/allow_root/allroots/AccessLevel.
---

# Sharing one item with another user, by username (jac 0.39)

Sharing is a cross-root grant, not a field on your own data. `jac-sv-multi-user` covers `grant`/`Jac.allow_root`/`allroots()`/`AccessLevel`; this skill covers the part that's specific to this feature: turning a typed username into a target root, sharing exactly one item read-only, and building "shared with me".

## Resolve a username to a root

`root` carries no username, but `Jac.allow_root` needs the target's root id. Store a profile under each user's own root right after login/signup, and search it with `allroots()`:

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

Call `ensure_profile(username)` from the client right after `jacLogin`/`jacSignup` succeed, where the typed username is already on hand - there is nowhere else to read it back from later. `grant` the `Profile` itself (READ) so other users' lookups can see it.

## Share exactly the one item, read-only

Grant only the node the user picked, never every node you own:

```jac
def:protect share_doc(doc_id: str, username: str) -> bool {
    d = find_own_doc(doc_id);                          # the ONE doc, not a loop
    if d is None { return False; }
    target = find_root_by_username(username.strip());
    if target is None or jid(target) == jid(root) { return False; }
    Jac.allow_root(d, UUID(jid(target)), AccessLevel.READ);  # jac:ignore[E1053]
    return True;
}
```

Looping `Jac.allow_root` over `[root -->][?:Doc]` instead of the one matched `d` shares every item you own with that user, not just the one they asked for - a trap that passes a quick look (the share "works") but leaks everything else you have. Reject your own username and one that doesn't resolve - both return `False` - and show that failure on the page; a `share_doc` that returns `True` with nothing displayed reads as broken even though the grant worked. `AccessLevel.READ` matches "share so they can read it"; granting `WRITE` lets them edit your document.

## "Shared with me" is a scan, not a stored list

Do not add a `shared_with: list[str]` field to the item and filter on it - that list lives on your own root and the person it names can never read it from theirs; sharing has to actually cross root isolation, so it is `allow_root` + `allroots()` or nothing. List what was granted by scanning every other root; the traversal itself returns only nodes you were granted, so no manual filtering is needed:

```jac
def:protect shared_with_me -> list[DocSummary] {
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

Build an actual "Shared with me" page and route that calls this - a working share action with no page to see the result on still fails the feature. Fetch a single shared item with the same `allroots()` scan (never the owner-only lookup used for "my documents"), and show it read-only: the grant is READ, so a save there will silently fail.
