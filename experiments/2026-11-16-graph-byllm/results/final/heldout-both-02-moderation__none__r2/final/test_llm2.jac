import from jaclang.byllm.lib { MockLLM }

obj Verdict {
    has abusive: bool;
    has reason: str;
}

sem Verdict.reason = "Short reason, under 15 words.";

glob llm = MockLLM(outputs=[
    Verdict(abusive=False, reason="fine"),
]);

def judge(text: str) -> Verdict by llm();
sem judge = "Decide whether a forum comment is abusive.";

with entry {
    v1 = judge("nice job");
    print(v1);
}
