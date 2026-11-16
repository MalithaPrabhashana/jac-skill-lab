import from jaclang.byllm.lib { MockLLM }

obj CharacterInfo {
    has name: str;
    has role: str;
}
sem CharacterInfo.name = "The character's name as it appears in the story.";
sem CharacterInfo.role = "A short phrase describing the character's role (e.g. 'knight', 'villain').";

obj RelationshipInfo {
    has from_name: str;
    has to_name: str;
    has kind: str;
}
sem RelationshipInfo.from_name = "The name of the character the relationship originates from.";
sem RelationshipInfo.to_name = "The name of the character the relationship points to.";
sem RelationshipInfo.kind = "A short phrase describing the kind of relationship (e.g. 'advises', 'fights').";

obj StoryExtraction {
    has characters: list[CharacterInfo];
    has relationships: list[RelationshipInfo];
}
sem StoryExtraction.characters = "Every distinct character mentioned in the story.";
sem StoryExtraction.relationships = "Every relationship between two characters mentioned in the story.";

glob llm = MockLLM(outputs=[
    StoryExtraction(
        characters=[
            CharacterInfo(name="Alice", role="knight"),
            CharacterInfo(name="Bob", role="wizard"),
            CharacterInfo(name="Carol", role="dragon")
        ],
        relationships=[
            RelationshipInfo(from_name="Bob", to_name="Alice", kind="advises"),
            RelationshipInfo(from_name="Alice", to_name="Carol", kind="fights"),
            RelationshipInfo(from_name="Carol", to_name="Alice", kind="threatens")
        ]
    )
]);

def extract_story(story: str) -> StoryExtraction by llm();
sem extract_story = "Read the short story and extract every character and every relationship between characters.";
sem extract_story.story = "The full text of the short story to analyze.";

node Character {
    has name: str;
    has role: str;
}

edge RelatesTo: Character --> Character {
    has kind: str;
}

walker ListRelationships {
    has target_name: str;
    has lines: list[str] = [];

    can find with Root entry {
        for c in [-->[?:Character]] {
            if c.name == self.target_name {
                visit c;
            }
        }
    }

    can list_rels with Character entry {
        out_edges = [edge here ->:RelatesTo:->];
        out_nodes = [here ->:RelatesTo:->];
        for i in range(len(out_edges)) {
            self.lines.append(f"{here.name} -[{out_edges[i].kind}]-> {out_nodes[i].name}");
        }

        in_edges = [edge here <-:RelatesTo:<-];
        in_nodes = [here <-:RelatesTo:<-];
        for i in range(len(in_edges)) {
            self.lines.append(f"{in_nodes[i].name} -[{in_edges[i].kind}]-> {here.name}");
        }
    }
}

with entry:__main__ {
    story = "Alice is a brave knight who protects the kingdom. Bob is a cunning wizard "
        + "who serves as Alice's advisor. Carol is a dragon who terrorizes the village. "
        + "Alice fought Carol to save the kingdom, and Carol has threatened to return.";

    print("=== Story ===");
    print(story);

    extraction: StoryExtraction = extract_story(story);

    print("\n=== Extracted characters (by llm) ===");
    for c in extraction.characters {
        print(f"{c.name}: {c.role}");
    }

    print("\n=== Extracted relationships (by llm) ===");
    for r in extraction.relationships {
        print(f"{r.from_name} -[{r.kind}]-> {r.to_name}");
    }

    # `root` persists across separate `jac run` invocations, so clear out any
    # Character nodes left over from a previous run before building a fresh graph.
    for old in [root -->[?:Character]] {
        del old;
    }

    node_map: dict[str, Character] = {};
    for c in extraction.characters {
        node_map[c.name] = root ++> Character(name=c.name, role=c.role);
    }
    for r in extraction.relationships {
        src = node_map[r.from_name];
        tgt = node_map[r.to_name];
        src +>:RelatesTo(kind=r.kind):+> tgt;
    }

    print("\n=== Graph built: Character nodes + typed RelatesTo edges ===");
    print(f"{len(node_map)} Character nodes created.");

    target = "Alice";
    print(f"\n=== Relationships for '{target}' ===");
    result = root spawn ListRelationships(target_name=target);
    for line in result.lines {
        print(line);
    }
}
