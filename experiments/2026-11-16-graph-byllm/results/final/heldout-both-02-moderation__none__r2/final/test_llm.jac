import from jaclang.byllm.lib { MockLLM }

obj Verdict {
    has abusive: bool;
    has reason: str;
}

glob llm = MockLLM(outputs=[
    Verdict(abusive=False, reason="fine"),
    Verdict(abusive=True, reason="insulting"),
]);

"""Decide whether a forum comment is abusive."""
def judge(text: str) -> Verdict by llm();

with entry {
    v1 = judge("nice job");
    v2 = judge("you are stupid");
    print(v1);
    print(v2);
}
