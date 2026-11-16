Write a language-tutor chat object in Jac using byLLM.

Contract (exact names):
- `enum Level { BEGINNER, INTERMEDIATE, ADVANCED }`
- `obj Correction` with fields `fixed: str` (the corrected sentence) and `mistakes: list[str]`
  (one short note per mistake; empty when the sentence was already right).
- `obj Tutor` with fields `language: str`, `level: Level` and `history: list[dict[str, any]]`
  (default empty), and these methods:
  - `def chat(message: str) -> str`, implemented by the model with `by llm`. It is a running conversation:
    byLLM keeps the messages in this tutor's `history`, so every call sees the earlier turns of the same
    tutor. The model must know the tutor's language and the learner's level.
  - `def correct(sentence: str) -> Correction`, implemented by the model with `by llm`. The model must be
    told: "Correct the learner's sentence." It is a one-off check: it does not take part in the
    conversation and does not change `history`.
  - `def mistakes_in(sentences: list[str]) -> int`: corrects each sentence once and returns the total
    number of mistakes.
  - `def restart() -> None`: forget the conversation so the next `chat` starts fresh.

No real model is available. Declare the model once at module level, exactly as
`glob llm = MockLLM(outputs=[...])` (import it from `jaclang.byllm.lib`), and use it with `by llm(...)`.
The hidden tests replace `llm` with their own MockLLM, so put any demo outputs you like in yours.

Write everything in `main.jac`. `jac check main.jac` must report no errors and `jac run main.jac` must run.
Hidden tests will import these names from `main.jac` and check their behaviour.
