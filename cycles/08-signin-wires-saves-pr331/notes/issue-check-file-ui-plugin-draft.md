NOT FILED. Draft for Malitha.

Title: `neojac check <file>` ignores the space's UI plugin and reports a false E1145

`neojac check front.jac` on a page module reports `module '@jac/runtime' has no 'mount'`, while `neojac check` and `neojac check --space site` on the same project pass and the app builds.

Project: an archwire with `space site: browser { entry front; }`, and in jac.toml:

```toml
[spaces.site.ui]
plugin = "dom"
```

```
$ neojac check front.jac
front.jac:3:30: error[E1145]: module '@jac/runtime' has no 'mount'
1 error
$ neojac check            # 0 errors
$ neojac check --space site   # 0 errors
```

neojac 0.6.15 (macos-aarch64, 62e4844c7e6d). Agents check the file they just wrote, so they hit this and change jac.toml looking for the cause: 6 and 4 E1145 results in two Haiku builds of the same game (c10b, c11c), about 9 tool calls in the first.

Expected: a file check of a module that one space holds uses that space's plugins, or says it is checking without them.
