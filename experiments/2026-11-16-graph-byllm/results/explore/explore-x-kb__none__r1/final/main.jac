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

obj Answer {
    has answer: str;
    has titles: list[str];
}

glob llm = MockLLM(outputs=[
    Answer(
        answer="Mars is the fourth planet from the Sun, known as the Red Planet "
               "because iron oxide on its surface gives it a reddish color.",
        titles=["Mars Overview"]
    ),
    Answer(
        answer="Cells are the basic structural and functional unit of living "
               "organisms; every known life form is built from one or more cells.",
        titles=["Cell Structure"]
    )
]);

"""Answer the question using only the information in the given reference docs.
Return the answer text plus the titles of the docs actually used to answer it."""
def answer_from_docs(question: str, docs: list[Doc]) -> Answer by llm();

walker CollectDocs {
    has docs: list[Doc] = [];

    can collect with Topic entry {
        for n in [here -->] {
            if isinstance(n, Doc) {
                self.docs.append(n);
            }
        }
        for n in [here -->] {
            if isinstance(n, Topic) {
                for d in [n -->] {
                    if isinstance(d, Doc) {
                        self.docs.append(d);
                    }
                }
            }
        }
    }
}

with entry {
    astronomy = Topic(name="Astronomy");
    physics = Topic(name="Physics");
    biology = Topic(name="Biology");

    mars_doc = Doc(
        title="Mars Overview",
        text="Mars is the fourth planet from the Sun. It is called the Red "
             "Planet because iron oxide is abundant on its surface."
    );
    moon_doc = Doc(
        title="Moon Facts",
        text="The Moon is Earth's only natural satellite and the fifth "
             "largest moon in the Solar System."
    );
    gravity_doc = Doc(
        title="Gravity Basics",
        text="Gravity is the force that attracts two bodies toward each "
             "other, proportional to their masses."
    );
    cell_doc = Doc(
        title="Cell Structure",
        text="Cells are the basic structural and functional unit of all "
             "known living organisms."
    );

    astronomy +>:HasDoc:+> mars_doc;
    astronomy +>:HasDoc:+> moon_doc;
    physics +>:HasDoc:+> gravity_doc;
    biology +>:HasDoc:+> cell_doc;

    astronomy +>:RelatedTo:+> physics;

    root ++> astronomy;
    root ++> physics;
    root ++> biology;

    print("=== Knowledge graph ===");
    print("Astronomy --HasDoc--> Mars Overview, Moon Facts");
    print("Astronomy --RelatedTo--> Physics");
    print("Physics   --HasDoc--> Gravity Basics");
    print("Biology   --HasDoc--> Cell Structure");

    print("\n=== Walker: collect docs starting at 'Astronomy' ===");
    astro_collector = CollectDocs() spawn astronomy;
    for d in astro_collector.docs {
        print(" -", d.title);
    }

    print("\n=== Walker: collect docs starting at 'Biology' (no related topics) ===");
    bio_collector = CollectDocs() spawn biology;
    for d in bio_collector.docs {
        print(" -", d.title);
    }

    print("\n=== Question answering with byLLM (MockLLM) ===");
    q1 = "What is Mars like?";
    a1 = answer_from_docs(question=q1, docs=astro_collector.docs);
    print("Q:", q1);
    print("A:", a1.answer);
    print("Used docs:", a1.titles);

    q2 = "What is a cell?";
    a2 = answer_from_docs(question=q2, docs=bio_collector.docs);
    print("\nQ:", q2);
    print("A:", a2.answer);
    print("Used docs:", a2.titles);
}
