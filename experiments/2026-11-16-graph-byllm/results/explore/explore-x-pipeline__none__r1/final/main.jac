import from jaclang.byllm.lib { MockLLM }

node Step {
    has kind: str;
}

edge Next: Step --> Step {}
edge Revise: Step --> Step {}

def outline_step(topic: str, notes: list[str]) -> str by llm();
sem outline_step = "Write a short outline for an article on the given topic, taking into account any notes already gathered from earlier steps in the writing pipeline.";
sem outline_step.topic = "The topic of the article to write.";
sem outline_step.notes = "Notes accumulated so far in the writing pipeline (empty on the first call).";

def draft_step(topic: str, notes: list[str]) -> str by llm();
sem draft_step = "Write a short draft paragraph for the article on the given topic, incorporating the outline and any prior reviewer feedback found in notes.";
sem draft_step.topic = "The topic of the article to write.";
sem draft_step.notes = "Notes accumulated so far, including the outline and, on a revision pass, the previous reviewer feedback.";

def review_step(topic: str, notes: list[str]) -> str by llm();
sem review_step = "Review the most recent draft in notes for the article on the given topic. If it needs another revision pass, say so and include the word 'revise'; otherwise approve it clearly.";
sem review_step.topic = "The topic of the article to write.";
sem review_step.notes = "Notes accumulated so far, including the draft to review.";

glob llm = MockLLM(outputs=[
    "Outline: (1) hook with a relatable problem, (2) explain the compounding mechanism, (3) give one concrete example, (4) call to action.",
    "Draft v1: Small daily habits seem trivial, but repeated every day they compound into large results over a year.",
    "Review: Good start, but it's too abstract - please revise to add a concrete numeric example of the compounding effect.",
    "Draft v2: Small daily habits compound: reading 10 pages a day is only 10 pages, but over a year that's 3,650 pages - several books worth of knowledge from a five-minute habit.",
    "Review: Much stronger now with a concrete example. Approved - ready to publish."
]);

walker Writer {
    has topic: str;
    has notes: list[str] = [];
    has revised: bool = False;

    can on_step with Step entry {
        if here.kind == "outline" {
            result = outline_step(self.topic, self.notes);
            self.notes.append(result);
            print(f"[outline] {result}");
            visit [here ->:Next:->];
        } elif here.kind == "draft" {
            result = draft_step(self.topic, self.notes);
            self.notes.append(result);
            print(f"[draft]   {result}");
            visit [here ->:Next:->];
        } else {
            result = review_step(self.topic, self.notes);
            self.notes.append(result);
            print(f"[review]  {result}");
            if "revise" in result.lower() and not self.revised {
                self.revised = True;
                print("[review]  -> sending back to draft for one more pass");
                visit [here ->:Revise:->];
            } else {
                print("[review]  -> approved, stopping");
            }
        }
    }
}

with entry:__main__ {
    outline_node = Step(kind="outline");
    draft_node = Step(kind="draft");
    review_node = Step(kind="review");

    outline_node +>:Next():+> draft_node;
    draft_node +>:Next():+> review_node;
    review_node +>:Revise():+> draft_node;

    topic = "Why small daily habits compound over time";
    print(f"=== Writing pipeline: '{topic}' ===\n");

    result = outline_node spawn Writer(topic=topic);

    print("\n=== Final notes ===");
    for i in range(len(result.notes)) {
        print(f"{i + 1}. {result.notes[i]}");
    }
}
