"""Answers a question by asking the model once, then streaming the answer back word by word."""

import time;
import from typing { Generator }
import from jaclang.byllm.lib { MockLLM }
import from store { find_question }

glob answer_variants: list[str] = [
    "Here is a simple way to think about it. Break the idea into small, familiar pieces, "
    "connect each piece to something you already know, and build up from there one step at "
    "a time. Most topics look complicated only because they are several simple ideas stacked "
    "together, so once you see the pieces separately the whole thing gets much easier to follow.",
    "Picture the idea as a small machine with a few moving parts. Name each part, figure out "
    "what it does on its own, and then watch how the parts push on each other once they are "
    "connected. Understanding usually comes from seeing the parts before the whole, not the "
    "other way around, so take it slowly and let the pieces click into place one at a time.",
    "Start from something you can already picture clearly, then change it a little bit at a "
    "time until it matches the new idea. Each small change is easy to follow on its own, and "
    "after a few of them you end up somewhere new without ever taking a step that felt hard. "
    "That is really all a tricky explanation is: a chain of small, easy steps."
];

glob answer_llm = MockLLM(outputs=[answer_variants[i % len(answer_variants)] for i in range(300)]);

def generate_answer(question: str) -> str by answer_llm();

sem generate_answer = "Explain things simply and clearly for a curious student, in a few short paragraphs.";
sem generate_answer.question = "The student's question.";

def:protect stream_answer(question_id: str) -> None {
    q = find_question(question_id);
    if q is None {
        return;
    }
    full = generate_answer(q.text);
    words = [w for w in full.split(" ") if w != ""];

    def chunks -> Generator[str, None, None] {
        for w in words {
            time.sleep(0.08);
            yield w + " ";
        }
    }

    report chunks();
}
