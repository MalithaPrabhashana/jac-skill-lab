Build a lunch poll web app in Jac: people type a lunch idea, vote for it, and see the running tally.

The project is already set up as a Jac web app (`jac.toml` with `kind = "web-app"`; the npm packages
are installed). There is no network, so no new packages can be installed.

Contract (hidden tests write `import from main { Choice, vote, tally }`):

- `node Choice` with fields `name: str` and `votes: int`. Every choice is a node attached to `root`, so
  it persists.
- `def:pub vote(name: str) -> int`: the name is trimmed of surrounding spaces and lowercased first.
  If it is then empty, store nothing and return `0`. Otherwise, if a `Choice` with that name is
  already attached to `root`, add one to its `votes`; if not, attach a new `Choice` with 1 vote.
  Return the choice's vote count after the vote. There is only ever one `Choice` per name.
- `def:pub tally() -> list[Choice]`: every `Choice` attached to `root`, most votes first; choices with
  equal votes are ordered by name, a to z.
- `main.jac` exports the client app as `def:pub app`, served at `/`. The page has:
  - a form with one text input whose placeholder is exactly `Lunch idea`, and a submit button labelled
    `Vote`. Submitting it calls `vote` with the typed text, then clears the input and refreshes the
    list without a page reload.
  - the tally from `tally()`, one line per choice, showing exactly `<name>: <votes>`, for example
    `pizza: 2`. The tally loads when the page opens, so votes are still shown after a reload.

You may put the server code in a second file that `main.jac` imports, as long as the names above
can be imported from `main`. No top-level code may run when another file imports `main.jac`.

`jac check .` must report no errors, `jac build` must succeed, and `jac run main.jac` must serve the
app at http://localhost:8000.
