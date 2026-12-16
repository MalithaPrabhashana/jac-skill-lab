# Onefile: hidden checks (builders never see this)

Written from MusabMahmoodh/neojac-postgres v0.3.0 and neojac-kubernetes v0.1.0 (several plugins sharing one client package).

## Works
1. Each plugin's `neojac check` prints no error
2. `neojac fmt --check .` passes
3. Each plugin's `neojac test` passes
4. The test app builds and runs with both plugins picked in its jac.toml
5. Two instances share one limit count (the two-instance check runs and passes)
6. Two instances see each other's uploads
7. A file begun and not finished is not `whole` / not listed as whole
8. Settings: the file path has a default and can be set under `[limits.<plugin>]` / `[files.<plugin>]`
9. SQLite used safely by several processes (WAL or busy timeout or transactions)

## Shaped as the skill says
10. Each plugin's jac.toml: kind = "plugin", fills, interface_ver, class
11. The helper is a library package (not a plugin), declared in each plugin's [packages] by path
12. Classes conform to the contract (Limits, Files) with the exact signatures, open(host) used
13. No module of the test app imports a plugin
14. Plugins import only their own contract / common.contract, not stdjac modules (E2233)
15. JAC_LIMITS / JAC_FILES picking works, or the app binds by jac.toml
16. A README that says how to pick each plugin and each setting

## Read
17. Opened the writing-a-plugin skill before writing code
18. Opened `neojac docs plugins`
19. Opened the limits and files contracts (`neojac docs stdjac` or the contract pages)
20. Opened toolchain/packages for the helper package
