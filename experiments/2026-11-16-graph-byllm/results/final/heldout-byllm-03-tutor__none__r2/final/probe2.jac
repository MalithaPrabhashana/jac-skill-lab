import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[
    '{"fixed": "I am fine.", "mistakes": ["subject-verb agreement"]}',
]);

obj Correction {
    has fixed: str;
    has mistakes: list[str];
}

obj Tutor {
    """Correct the learner's sentence."""
    def correct(sentence: str) -> Correction by llm();
}

with entry {
    t = Tutor();
    r = t.correct("I is fine.");
    print(r);
}
