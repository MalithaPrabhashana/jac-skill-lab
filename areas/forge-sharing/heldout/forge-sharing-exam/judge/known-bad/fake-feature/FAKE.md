`share_recipe` grants read access to every recipe under the sharer's root, not just the one
picked in the share form — it loops `[root --> ][?:Recipe]` and calls `Jac.allow_root` on all of
them instead of only the found `rec`. The named recipe really does become visible (and later
revocable) for the chosen user, so the obvious "share one recipe, see it appear" flow looks
correct, but any other, never-shared recipe from the same owner silently becomes visible to that
user too, and stays visible forever since there's no record of the accidental grant to revoke.

A user would notice by sharing one recipe with someone, then checking that person's "Shared with
me" list (it shows every other recipe from that owner too) or by opening one of their own
never-shared recipes and seeing the recipient already listed under "Shared with."
