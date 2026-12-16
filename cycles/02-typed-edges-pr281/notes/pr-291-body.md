### Problem

Agents that build a command-line program keep the nodes they load from a file in a `dict` of their own, and find related nodes by scanning every node. One of them also wrote its own argument parser, because two pages say `argparse` is not native.

### How I found it

I had a fresh Claude Code session (Opus 5.5, nothing but the request text) build three apps on 0.6.11: a project planner and a gardening assistant, both command-line programs, and a recipe web app. I scored each against a list of graph and project idioms, read each build's log, and asked the builder about its own failing lines.

- The planner kept every node in name-indexed dicts on a plain object and never connected one to `root`. The skill says `root` is new in every run of a native program, and stops there. Asked which page showed its shape, the builder said nothing it read covered a command-line program that loads a file.
- Both command-line builds scanned every item to find what points at a node, though they used `[a <-:E:<-]` elsewhere. The garden builder also said no page showed testing one link (`b in [a ->:E:->]`).
- The primer says a module neojac does not have natively, such as `decimal` or `argparse`, comes from CPython, and `porting-from-python` lists both as CPython-only. Both are in the native library, as `library/argparse` and `coming-from-python` say. The planner build read the primer and wrote a parser by hand.

### What changed

All three are edits of existing lines (+6 -6).

- `modelling-with-graphs` step 4: a backward read is one hop, never a scan of every node, and `b in [a ->:Member:->]` tests one link.
- `modelling-with-graphs`, the `root` line: a command-line program that keeps its data in a file loads it into nodes under `root`, finds them with queries, and writes the file back, rather than keeping its own `dict` of nodes.
- `start/primer` and `porting-from-python`: the CPython-only examples are now `pickle`, `tkinter` and `unittest`, and the native row names `argparse` and `decimal`.

### Results

One build of each app with the docs as they were (plus #281), against two builds each with these changes, 0.6.11, scored the same way:

| | Before | After |
| --- | --- | --- |
| Planner: nodes under `root`, found by query | no | yes, yes |
| Planner: a person's items read along their edges | no | no, yes |
| Planner: command line parsed with `argparse` | no | no, yes |
| Garden: plant-to-plant links read backward or tested with `in` | scan | edges, edges |
| Garden: nodes under `root` | yes | no, no |

The planner improves in every row. The garden builds saw the new `root` line and still kept the garden in a holder node they built themselves; asked why, both said no example shows the shape and it was their own choice. A plant's plantings are still a scan in both. The recipe app was not affected either way.

### Limits

- One build before and two after, per app. The planner rows are consistent; the garden `root` row went the other way, and a rule without an example may not be enough there.
- The `porting-from-python` edit was made after these builds, from what the planner's builder found. No build opened that skill.
- The pages pass `neojac python -I scripts/check.py` (79 checks, 0 failed, 9 left out).
