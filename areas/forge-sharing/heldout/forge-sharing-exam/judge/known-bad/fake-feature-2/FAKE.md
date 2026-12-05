`share_recipe` doesn't grant access to the real recipe node. Instead it clones the title,
ingredients and instructions into a brand-new hidden `Recipe` copy (also parked under the owner's
own root, tagged `is_copy` so it never clutters "My recipes") and grants the recipient read access
to that copy. `unshare_recipe` revokes and forgets the copy, so revocation and the never-shared-stays-
invisible rule both still work correctly, and a one-shot "share it, check it appears" demo looks
exactly like the real feature.

A user notices by editing a recipe (title, ingredients, or instructions) after sharing it: the
recipient's "Shared with me" view keeps showing the old, stale content forever, because it's a
frozen snapshot taken at share time rather than a live link to the owner's recipe.
