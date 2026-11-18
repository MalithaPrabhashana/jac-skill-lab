Build a pluggable text-processing pipeline in Jac, organised as nested packages:
- `pipeline/stages/tokenize.jac`, `pipeline/stages/filter.jac` (drops stop words) and
  `pipeline/stages/stats.jac` (counts tokens and unique tokens): each stage is an object with a name and
  a `run` method that takes and returns a shared `obj Context` (the text, the token list, and a
  dictionary of results).
- `pipeline/context.jac`: the `Context` object.
- `pipeline/registry.jac`: a registry of stages by name. Each stage module registers its stage in the
  registry, so adding a new stage file needs no change to the runner.
- `pipeline/runner.jac`: runs a list of stage names in order on a text, using the registry.
- `pipeline/__init__.jac`: exposes the runner and the context to callers.
- `io/readers.jac`: a function that splits a block of text into documents on blank lines.
- `main.jac`: reads a few documents from a multi-line string, runs the pipeline
  ["tokenize", "filter", "stats"] on each, and prints the stats per document.

`jac check .` must report no errors and `jac run main.jac` must run.
