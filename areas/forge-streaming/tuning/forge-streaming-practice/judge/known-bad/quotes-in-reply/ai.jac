"""The chatbot's answer, streamed out to the page one word at a time."""

import time;
import from typing { Generator }
import from jaclang.byllm.lib { MockLLM }
import from store { find_chat, add_message }

glob reply_llm = MockLLM(outputs=[
    "Streaming sends the reply to your screen piece by piece as it is generated so you can start reading before the whole answer is ready instead of waiting in silence for everything at once."
    for _ in range(200)
]);

def generate_reply(question: str) -> str by reply_llm();

sem generate_reply = "Answer the user's question in 2 to 3 full sentences.";
sem generate_reply.question = "The user's question.";

def:pub ask(chat_id: str, question: str) -> None {
    # Node writes only commit on the normal request path, before `report` hands
    # off to streaming - so the user's turn is saved here, outside the generator.
    c = find_chat(chat_id);
    if c is None {
        return;
    }
    add_message(chat_id, "user", question);

    def stream -> Generator[str, None, None] {
        full = generate_reply(question);
        words = full.split(" ");
        for w in words {
            time.sleep(0.3);
            yield w + " ";
        }
    }
    report stream();
}
