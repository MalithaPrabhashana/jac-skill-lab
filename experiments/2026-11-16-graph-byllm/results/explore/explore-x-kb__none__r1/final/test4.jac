import from jaclang.byllm.lib { MockLLM }

obj Answer {
    has answer: str;
    has titles: list[str];
}

glob llm = MockLLM(outputs=[
    Answer(answer="42", titles=["DocA", "DocB"]),
    Answer(answer="second", titles=["DocC"])
]);

def answer_question(question: str, context: str) -> Answer by llm();

with entry {
    result = answer_question(question="what is the meaning of life?", context="some context");
    print(result);
    print(result.answer);
    print(result.titles);
    result2 = answer_question(question="second q", context="ctx2");
    print(result2.answer, result2.titles);
}
