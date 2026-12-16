@marsninja one question before this goes further, in the spirit of your note on #281. The new `### reads` section in `decorators.md` (and the E1643 row in the `language-models-and-agents` skill) says that a field or item read back out of an object is not the call's own, even when the call made the object:

```jac
f = Fit();
f.good.append(x);   # E1643 on 0.6.11
```

The fix it teaches is to build the list in a local and make the object last. Three builders fixed real E1643s that way and kept `@reads`. Is that the rule `@reads` is meant to have, or a limit of the checker that will go away? If it is the checker, I'll drop the section's advice and list it under "Not changed here" like the `enumerate`/`zip` case.

I also removed three places that taught around the compiler or stdjac in abbeaa49: branching on `ByError` text, the plain-wire hint E2346 gives in a test annex, and importing `Part`/`PartKind` from `llm.contract`.
