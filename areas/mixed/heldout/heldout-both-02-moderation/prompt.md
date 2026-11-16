Write a moderator for forum comment threads in Jac, using nodes, edges, a walker and byLLM.

Contract (exact names):
- `obj Verdict` with fields `abusive: bool` and `reason: str`.
- `node Comment` with `author: str`, `text: str`, `hidden: bool` (default False) and `reason: str`
  (default "").
- `edge Reply` from a comment to a reply to it, with a field `at: int` (the minute the reply was posted).
  Every comment except the top one is a reply to exactly one comment.
- `def reply(parent: Comment, child: Comment, at: int) -> None`: record that `child` replies to `parent`.
- `def judge(text: str) -> Verdict`, implemented by the model with `by llm`. The model must be told:
  "Decide whether a forum comment is abusive." and, for the reason field, "Short reason, under 15 words."
- `def moderate(top: Comment) -> list[str]`: using a walker, go through the thread under `top` (including
  `top`). Each comment that is not hidden is judged once with its text. An abusive one becomes hidden,
  keeps the verdict's reason in `reason`, and its replies (and their replies) are not judged at all.
  Comments that were already hidden are not judged either, and neither is anything under them.
  Returns the authors of the comments hidden by this call, sorted.
- `def visible_count(top: Comment) -> int`: how many comments in the thread under `top` (including `top`)
  are shown: not hidden and not under a hidden comment. Does not call the model.
- `def path_to_top(c: Comment) -> list[str]`: authors from `c` up to the top of its thread, starting with
  `c`'s author.
- `def late_replies(c: Comment, after: int) -> list[str]`: authors of the direct replies to `c` posted
  after minute `after`, sorted.

No real model is available. Declare the model once at module level, exactly as
`glob llm = MockLLM(outputs=[...])` (import it from `jaclang.byllm.lib`), and use it with `by llm(...)`.
The hidden tests replace `llm` with their own MockLLM, so put any demo outputs you like in yours.

Write everything in `main.jac`. `jac check main.jac` must report no errors and `jac run main.jac` must run.
Hidden tests will import these names from `main.jac` and check their behaviour.
