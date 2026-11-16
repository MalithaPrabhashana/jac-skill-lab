import from jaclang.byllm.lib { MockLLM }

# Swap this for `Model(model_name="gpt-4o")` (or any other provider) to run
# against a real LLM -- nothing else in this file needs to change.
glob llm = MockLLM(outputs=[
    "Outline: 1) Hook, 2) why ocean plastic matters, 3) a call to action.",
    "Draft: Our oceans are choking on plastic, and the problem keeps growing "
    "every year as millions of tons of waste enter the sea.",
    "revise - the draft is too short and never delivers the call to action "
    "the outline promised.",
    "Draft: Our oceans are choking on plastic, and the problem keeps growing "
    "every year as millions of tons of waste enter the sea. We can reverse "
    "this: back cleanup initiatives, cut single-use plastics, and push for "
    "stronger policy.",
    "approved - the draft now matches the outline and ends with a clear "
    "call to action.",
]);

node Outline {}
node Draft {}
node Review {}

def write_outline(topic: str, notes: list[str]) -> str by llm();
sem write_outline = "Write a short outline for an article on the given topic, using any notes already gathered.";
sem write_outline.topic = "The article's topic.";
sem write_outline.notes = "Notes produced by earlier steps so far, in order.";

def write_draft(topic: str, notes: list[str]) -> str by llm();
sem write_draft = "Write a short draft paragraph for an article on the given topic. Use the notes so far, especially the outline and any review feedback, to improve the draft.";
sem write_draft.topic = "The article's topic.";
sem write_draft.notes = "Notes produced by earlier steps so far, in order.";

def write_review(topic: str, notes: list[str]) -> str by llm();
sem write_review = "Review the latest draft for the given topic against the notes so far. If the draft needs another pass, start the answer with the word 'revise' and explain why. If the draft is ready, start the answer with the word 'approved' and explain why.";
sem write_review.topic = "The article's topic.";
sem write_review.notes = "Notes produced by earlier steps so far, including the outline and draft.";

walker WritingAgent {
    has topic: str;
    has notes: list[str] = [];
    has revised: bool = False;

    can on_outline with Outline entry {
        self.notes.append(write_outline(self.topic, self.notes));
        visit [-->];
    }

    can on_draft with Draft entry {
        self.notes.append(write_draft(self.topic, self.notes));
        visit [-->];
    }

    can on_review with Review entry {
        result = write_review(self.topic, self.notes);
        self.notes.append(result);
        if result.lower().startswith("revise") and not self.revised {
            self.revised = True;
            visit [<--];
        }
    }
}

with entry:__main__ {
    outline_n = Outline();
    draft_n = Draft();
    review_n = Review();

    root ++> outline_n;
    outline_n ++> draft_n;
    draft_n ++> review_n;

    agent = outline_n spawn WritingAgent(topic="ocean plastic cleanup");

    print("=== Notes after the writing agent ran ===");
    idx = 1;
    for note in agent.notes {
        print(f"{idx}. {note}");
        idx += 1;
    }
}
