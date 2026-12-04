`share_list` no longer grants the recipient real access to the owner's `ShoppingList` node
(`Jac.allow_root(...)` is removed). Instead it clones the list's name and items into a brand-new
node under the recipient's own root, flagged `shared=True`. "My lists" and "Shared with me" each
filter on that flag so both users see what looks like one shared list right after sharing.

A user would notice by testing sync after the initial share: have the owner add or check off an
item, then reload the recipient's "Shared with me" view (or vice versa) — the two copies have
silently diverged and neither side's changes show up for the other, even though the share
succeeded and both lists displayed items at the moment of sharing.
