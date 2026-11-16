import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[]);

obj Verdict {
    has abusive: bool;
    has reason: str;
}
sem Verdict.reason = "Short reason, under 15 words.";

node Comment {
    has author: str;
    has text: str;
    has hidden: bool = False;
    has reason: str = "";
}

edge Reply: Comment --> Comment {
    has at: int;
}

def reply(parent: Comment, child: Comment, at: int) -> None {
    parent +>:Reply(at=at):+> child;
}

def judge(text: str) -> Verdict by llm();
sem judge = "Decide whether a forum comment is abusive.";
sem judge.text = "The comment text.";

walker Moderator {
    has hidden_authors: list[str] = [];

    can step with Comment entry {
        if here.hidden {
            skip;
        }
        verdict = judge(here.text);
        if verdict.abusive {
            here.hidden = True;
            here.reason = verdict.reason;
            self.hidden_authors.append(here.author);
        } else {
            visit [here ->:Reply:->];
        }
    }
}

def moderate(top: Comment) -> list[str] {
    w = Moderator();
    top spawn w;
    return sorted(w.hidden_authors);
}

walker Counter {
    has count: int = 0;

    can step with Comment entry {
        if here.hidden {
            skip;
        }
        self.count += 1;
        visit [here ->:Reply:->];
    }
}

def visible_count(top: Comment) -> int {
    w = Counter();
    top spawn w;
    return w.count;
}

def path_to_top(c: Comment) -> list[str] {
    authors: list[str] = [c.author];
    cur = c;
    parents = [cur <-:Reply:<-];
    while len(parents) > 0 {
        cur = parents[0];
        authors.append(cur.author);
        parents = [cur <-:Reply:<-];
    }
    return authors;
}

def late_replies(c: Comment, after: int) -> list[str] {
    children = [c ->:Reply:at > after:->];
    return sorted([ch.author for ch in children]);
}

with entry:__main__ {
    top = Comment(author="alice", text="Great discussion topic!");
    r1 = Comment(author="bob", text="I disagree, you're an idiot.");
    r2 = Comment(author="carol", text="Interesting point, thanks for sharing.");
    r1_1 = Comment(author="dave", text="This should never have been posted.");

    reply(top, r1, 5);
    reply(top, r2, 7);
    reply(r1, r1_1, 10);

    llm.outputs = [
        Verdict(abusive=False, reason="Polite disagreement, not abusive."),
        Verdict(abusive=True, reason="Contains a personal insult."),
        Verdict(abusive=False, reason="Friendly and on topic."),
    ];

    hidden = moderate(top);
    print(hidden);
    print(visible_count(top));
    print(path_to_top(r1_1));
    print(late_replies(top, 6));
}
