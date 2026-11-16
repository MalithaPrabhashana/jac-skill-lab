import from jaclang.byllm.lib { MockLLM }

node Topic {
    has name: str;
}

node Doc {
    has title: str;
    has text: str;
}

edge HasDoc: Topic --> Doc {}
edge RelatedTo: Topic --> Topic {}

obj DocInfo {
    has title: str;
    has text: str;
}
sem DocInfo.title = "The document's title.";
sem DocInfo.text = "The document's full text content.";

obj Answer {
    has answer: str;
    has used_titles: list[str];
}
sem Answer.answer = "A concise answer to the question, grounded only in the given docs.";
sem Answer.used_titles = "Titles of the docs actually used to produce the answer.";

glob llm = MockLLM(outputs=[
    Answer(
        answer="Neural networks learn by adjusting their internal weights: backpropagation computes gradients of the error, and gradient descent uses those gradients to update the weights so predictions improve over many examples.",
        used_titles=["Neural Network Basics", "Backpropagation"]
    )
]);

def answer_question(question: str, docs: list[DocInfo]) -> Answer by llm();
sem answer_question = "Answer the question using only the given candidate docs, then report which doc titles were actually used to produce the answer.";
sem answer_question.question = "The question to answer.";
sem answer_question.docs = "Candidate documents (title + text) that may contain information relevant to the question.";

walker CollectDocs {
    has start: bool = True;
    has docs: list[DocInfo] = [];

    can on_topic with Topic entry {
        visit [here ->:HasDoc:->];
        if self.start {
            self.start = False;
            visit [here ->:RelatedTo:->];
        }
    }

    can on_doc with Doc entry {
        self.docs.append(DocInfo(title=here.title, text=here.text));
    }
}

with entry:__main__ {
    topic_ml = Topic(name="Machine Learning");
    topic_nn = Topic(name="Neural Networks");
    topic_stats = Topic(name="Statistics");

    doc1 = Doc(title="Intro to ML", text="Machine learning is a field of AI that builds systems which learn from data.");
    doc2 = Doc(title="Supervised Learning", text="Supervised learning trains models on labeled examples to predict outputs.");
    doc3 = Doc(title="Neural Network Basics", text="Neural networks are layered models of interconnected nodes inspired by the brain.");
    doc4 = Doc(title="Backpropagation", text="Backpropagation computes gradients to train neural networks via gradient descent.");
    doc5 = Doc(title="Probability Primer", text="Statistics studies how to collect, analyze, and interpret data using probability.");

    topic_ml +>:HasDoc():+> doc1;
    topic_ml +>:HasDoc():+> doc2;
    topic_nn +>:HasDoc():+> doc3;
    topic_nn +>:HasDoc():+> doc4;
    topic_stats +>:HasDoc():+> doc5;

    topic_ml +>:RelatedTo():+> topic_nn;
    topic_ml +>:RelatedTo():+> topic_stats;

    print("=== Knowledge graph ===");
    print(f"Topic '{topic_ml.name}' --related--> '{topic_nn.name}', '{topic_stats.name}'");

    result = topic_ml spawn CollectDocs();
    docs = result.docs;

    print(f"\n=== Docs collected starting from '{topic_ml.name}' ===");
    for d in docs {
        print(f"  - {d.title}");
    }

    question = "How do neural networks learn from data?";
    answer = answer_question(question, docs);

    print("\n=== Question answering (via by llm, MockLLM) ===");
    print(f"Q: {question}");
    print(f"A: {answer.answer}");
    print(f"Used docs: {answer.used_titles}");
}
