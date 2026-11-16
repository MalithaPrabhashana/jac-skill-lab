import from main { <names from the contract> }

# One test per behaviour. Include cases the prompt does not spell out (cycles, duplicates,
# direction, empty input). Never depend on internals the prompt does not fix (retry counts,
# message formatting): those make correct solutions fail.
test "<behaviour 1>" {
    assert True;
}
