# The method

One cycle:

1. **Build.** Fresh Claude Code sessions build a test app from its request alone (`apps/`), on a
   pinned neojac release. `NEOJAC_CARRIED` points each build at one docs set, so only the text
   differs between builds.
2. **Read the log.** Errors, pages opened, how much docs text was read (`tools/struggle.py`).
3. **Interview.** Reopen each builder's own session and ask about its own failing lines and the
   pages it read (`tools/interview.sh`). Ask about events, not what it "thought".
4. **Classify.** Is the cause the docs or the compiler? Only docs causes go in a docs PR. A docs
   workaround for a compiler bug is wrong once the bug is fixed.
5. **Change.** Edit, reuse or delete before adding. Examples move agents far more than wording.
6. **Prove.** Rebuild the same apps with the old and new docs on the same night. One scorer per
   app scores every build blind against [rules.md](rules.md): pass 1, partial 0.5.
7. **PR,** with the numbers, what is not proven, and what is left to the compiler.

What we learned about the method so far:

- Small wording edits barely move agents. Examples they can copy, text in the skill open at that
  moment, and the compiler's own messages do.
- Skipping the interviews costs more than it saves (cycle 06).
- A control arm every night: without one a result cannot be read (cycle 01's split-pages test).
- Set the bar for shipping before the results come in.
