# Story-to-graph demo: extract characters/relationships from a short story
# with byLLM, build a character graph from the result, and walk it.
# Runs offline against MockLLM; swapping in a real Model would need no other changes.

import from jaclang.byllm.lib { MockLLM }

obj Character {
    has name: str;
    has role: str;
}
sem Character.name = "The character's name, exactly as it appears in the story.";
sem Character.role = "The character's role in the story (e.g. protagonist, mentor, villain, narrator).";

obj Relationship {
    has from_name: str;
    has to_name: str;
    has kind: str;
}
sem Relationship.from_name = "The name of the character the relationship originates from, exactly as it appears in the story.";
sem Relationship.to_name = "The name of the character the relationship points to, exactly as it appears in the story.";
sem Relationship.kind = "A short label for the relationship (e.g. friend, rival, mentor, sibling, lover).";

obj StoryGraph {
    has characters: list[Character];
    has relationships: list[Relationship];
}
sem StoryGraph.characters = "Every distinct character mentioned in the story.";
sem StoryGraph.relationships = "Every relationship between two characters described or implied by the story.";

node CharacterNode {
    has name: str;
    has role: str;
}

edge RelatesTo: CharacterNode --> CharacterNode {
    has kind: str;
}

glob llm = MockLLM(outputs=[
    StoryGraph(
        characters=[
            Character(name="Mira", role="protagonist"),
            Character(name="Old Tomas", role="mentor"),
            Character(name="Quill", role="rival")
        ],
        relationships=[
            Relationship(from_name="Mira", to_name="Old Tomas", kind="student"),
            Relationship(from_name="Old Tomas", to_name="Mira", kind="mentor"),
            Relationship(from_name="Mira", to_name="Quill", kind="rival"),
            Relationship(from_name="Quill", to_name="Mira", kind="rival")
        ]
    )
]);

def analyze_story(text: str) -> StoryGraph by llm();
sem analyze_story = "Read the given short story and identify every distinct character in it along with their role, and every relationship between two characters described or implied by the story.";
sem analyze_story.text = "The full text of a short story to analyze for characters and relationships.";

def build_graph(graph_data: StoryGraph) -> dict[str, CharacterNode] {
    nodes: dict[str, CharacterNode] = {};
    for c in graph_data.characters {
        nodes[c.name] = CharacterNode(name=c.name, role=c.role);
    }
    for r in graph_data.relationships {
        if r.from_name in nodes and r.to_name in nodes {
            nodes[r.from_name] +>:RelatesTo(kind=r.kind):+> nodes[r.to_name];
        }
    }
    return nodes;
}

obj Relation {
    has other: str;
    has kind: str;
}

walker ListRelationships {
    has found: list[Relation] = [];

    can step with CharacterNode entry {
        for other in [here ->:RelatesTo:->] {
            e = [edge here ->:RelatesTo:-> other][0];
            self.found.append(Relation(other=other.name, kind=e.kind));
        }
    }
}

def relationships_of(c: CharacterNode) -> list[Relation] {
    w = ListRelationships();
    c spawn w;
    return w.found;
}

with entry {
    story = "Mira grew up in the village under the quiet guidance of Old Tomas, who taught her everything he knew about the old magic. Though she respected him deeply, Mira's fiercest challenge came from Quill, a sharp-tongued rival who competed with her at every turn.";

    print("=== analyze_story on the short story ===");
    graph_data = analyze_story(story);

    print("Characters:");
    for c in graph_data.characters {
        print(f"- {c.name} ({c.role})");
    }

    print("\nRelationships:");
    for r in graph_data.relationships {
        print(f"- {r.from_name} --[{r.kind}]--> {r.to_name}");
    }

    print("\n=== building the character graph ===");
    nodes = build_graph(graph_data);
    print(f"Created {len(nodes)} CharacterNode(s) and {len(graph_data.relationships)} RelatesTo edge(s).");

    print("\n=== walking the graph: who is Mira related to? ===");
    mira_rels = relationships_of(nodes["Mira"]);
    for r in mira_rels {
        print(f"- Mira --[{r.kind}]--> {r.other}");
    }
}
