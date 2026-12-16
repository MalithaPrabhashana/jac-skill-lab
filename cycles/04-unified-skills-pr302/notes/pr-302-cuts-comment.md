I tested the two cuts the description listed as untested: the npm details in `using-npm-packages` step 3 and the desktop installer details in `building-an-app`, which now live only in `neojac docs npm` and `neojac docs installing`.

Two apps that need them, each built once with the skills before this PR and once with it, on 0.6.11. Moodlog is a mood journal page that must use `marked`, `chart.js` and `flatpickr` from npm. Focusdesk is a focus timer that must ship as a macOS installer with a name, version and icon.

| | Before | This PR |
| --- | --- | --- |
| Moodlog: passes `check`, all three packages in use | yes | yes |
| Moodlog: JavaScript interop errors (E1308 and the like) | 6 | 2 |
| Moodlog: other errors, reserved words left out | 28 | 9 |
| Focusdesk: passes `check`, `.dmg` built with name, version, publisher and icon | yes | yes |
| Focusdesk: errors during the build | 29 | 6 |

Both builders on this PR opened the page the skill now points to (`neojac docs npm` once, `neojac docs installing` three times) and found what they needed there. Neither showed any sign the shorter skill held it back.

The PR-side Moodlog build also hit E0013 28 times, all on one variable named `entry`. That rule is unchanged by this PR, and the build before it hit the same word.

One build is not in this table: the first PR-side Moodlog build downloaded the v0.6.11 skills from GitHub instead of reading the ones it was given, so it was not testing this PR. I reran it with the builder told to read skills only through `neojac`.
