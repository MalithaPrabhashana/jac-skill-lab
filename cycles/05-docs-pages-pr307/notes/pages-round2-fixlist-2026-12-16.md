# Pages round, fix list 2 (from 18 interviews of 2026-12-15 night)

Source: runs/2026-12-16-pages-*/*/interview-pages-round.txt. Each item: who saw it, how verified on 0.6.11, class (docs / compiler-for-Jason).

## Docs fixes (to make on docs/pages-unified)

### modules-layers
1. Line 16 "up to ten modules ... has no layer" vs line 42 "from five boxes a project may group" vs the table "5 to 16 | 2 | Layers at the top" (reads as required). Say once: layers are allowed from five boxes, never required up to ten; the table gives the most levels, not the required number. (main302 larder1, larder2, planboard1, planboard2)
2. Line 76-77 "a rule no wire uses is E2205": add "a target no wire reaches is E2206; add each target with the first wire that needs it". (main302 larder1; pages larder2 hit E2206 after reading the whole page)
3. E2098: a name in `graph layers` needs its module file; write the module first or add the name when you write it. (main302 planboard2; pages larder3 E2098 'web')

### modules-wiring
4. Near line 36: with `|`, every consumer must use every name (else E1146); otherwise use the bracketed list. The skill says it; the page does not. (main302 larder2)
5. Near line 41: a type written only in an annotation, and an edge type written only in `+>:E:+>` or `[a ->:E:->]`, must be wired; missing, they show as E2018 "unknown type" and E1098 "is not an edge", not as E2346. (main302 planboard1: 13 of 14 E2018; pages planboard1, plotkeeper2: E1098; pages planboard3: E2018 x16)
6. E2346 pointing into a test annex: use `include`, not the wire the message gives. (main302 planboard2)
7. Lines 14-15: archwire holds no docstring "outside its graph blocks" (layer docstrings are inside). (main302 larder1)
8. Check "One wire joins each provider to each consumer" (line 103) against include + plain wire between the same pair (main302 planboard1 has both and passes). VERIFY.

### decorators (reads) and by-and-sem (Tools)
9. reads: an object's field read back out is not the call's own: `f = Fit(); f.good.append(x)` is E1643; build the list in a local and pass it to the constructor. VERIFIED 0.6.11 (scratchpad/verify/reads1.jac).
10. reads: reading edges (`[b ->:E:->]`, filters) is allowed. VERIFIED 0.6.11.
11. reads: show the import (`import from jaclang.comptime { reads }`).
12. by-and-sem Tools summary: add "walks a graph (spawn, visit)" or just link the full list. (pages plotkeeper1, plotkeeper2, main302 plotkeeper1: spawn of a read-only walker was the cause)
13. reads: the usual fix besides dropping @reads (build in locals, construct last). (main302 plotkeeper2)

### by-answerers / by-and-sem (testing without a model)
14. Show one way to swap the answerer in tests: `glob reader: dyn By = llm(...); def read(p: File) -> R by reader;` and a test assigns `reader = Fixed(...)`. Every Receiptbox builder invented its own; E1482 (By without dyn) in all 4. VERIFY the glob form on 0.6.11.

### other pages
15. variables.md `del`: one line pointing to connecting.md#disconnecting for nodes and edges. (`neojac docs del` opened Variables for a builder looking for disconnect; pages plotkeeper2)
16. edge-references: commas in a filter mean "and"; there is no "or". VERIFY. (pages planboard2)

## Compiler / tool, for Jason (not docs)
- E1098 "is not an edge" and E2018 "unknown type" for a declared edge or type that is only unwired: should name the wire like E2346.
- E2346 suggests a plain wire for a name only a test annex uses (should suggest include).
- E1643 through a call chain whose body is in an impl annex is reported at the declaration, not the statement.
- E1097: isinstance narrowing of jobj's `any` is not applied to a connect/disconnect operand (pages larder1). VERIFY before filing.
- Plugin default model gpt-5-mini is retired for an OpenAI key (known).

## Added after the Receiptbox / larder3 / planboard3 interviews

### by-answerers: a section "Standing in for the model in tests" (or extend the existing answerer section)
17. Keep the answerer in a variable: `glob reader: dyn By = llm(...); def read(p: File) -> R by reader;`; a test assigns `reader = Fixed(...)`. `llm(...)` is a `dyn By` and a `dyn ByStreams`. The `by` expression is evaluated on every call (say it here, not only on by-and-sem). VERIFIED 0.6.11 (scratchpad/verify/swap.jac). No docs page has `dyn By` today; E1482 in all 4 Receiptbox builds.
18. A stand-in fakes a failure by raising `ByError("...")`; a stand-in's own `call.decode` raises `CodecError`, which reaches the caller as `CodecError` (not ByError). VERIFY.
19. A stand-in given `conversation` must append the turns itself; `llm` does it for you. VERIFY.
20. `File` is built in, not imported (E2234); the ByCall row uses it. `decode` is None for a streamed call. The import list should also name `CodecError`, `Shown`, `Message` (from stdjac?). VERIFY each.
21. A parameter inside a call in the by expression (`by chatter(history)` vs `by chatter(conversation=history)`): is it still sent to the model as an argument? Two builders saw different results. VERIFY against by-and-sem "A parameter the answerer takes whole" and say it plainly.
22. A test annex sees only its module's imports (main302 receiptbox1: unknown type 'ByCall' in an annex). VERIFY; if so, one line in the test-stand-in section.

### llm ByError table
23. With `openai`, a missing key is also `answered 401`; to tell it from a wrong key, check `OPENAI_API_KEY` / `JAC_LLM_KEY` yourself. (both Receiptbox arms)
24. `<body>` is the API's reply, often JSON over several lines.
25. Model the provider does not serve: observed `answered 404` with openai (builder probe, live). Can say "for example 404 when the model is unknown to the provider" only if reproduced; otherwise leave.

### decorators reads (extends 9-13)
26. One worked example of the mistake and the fix: `d.setdefault(k, []).append(x)` / `row = d[k]; row.n += 1` is E1643; `d[k] = d.get(k, []) + [x]` or build locals and construct last passes. VERIFY both.

### files
27. by-and-sem "A file among the arguments": a File whose bytes are not its type raises FileError when made (not ByError); link apps/files. (pages receiptbox2)

### Compiler / tool for Jason (added)
- @reads: `for (i, c) in enumerate(row)` over a parameter is E1643, while the same in a comprehension passes (pages receiptbox1, scratch-reduced). VERIFY before listing.
- ByError has no kind; programs must match English text whose stability is not stated (both Receiptbox arms; already on the list).
