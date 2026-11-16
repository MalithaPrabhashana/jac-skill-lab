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

walker Moderate {
    has hidden_authors: list[str] = [];

    can step with Comment entry {
        if here.hidden {
            skip;
        }
        v = judge(here.text);
        if v.abusive {
            here.hidden = True;
            here.reason = v.reason;
            self.hidden_authors.append(here.author);
            skip;
        }
        visit [here ->:Reply:->];
    }
}

def moderate(top: Comment) -> list[str] {
    w = Moderate();
    top spawn w;
    return sorted(w.hidden_authors);
}

def visible_count(top: Comment) -> int {
    if top.hidden {
        return 0;
    }
    count = 1;
    for child in [top ->:Reply:->] {
        count += visible_count(child);
    }
    return count;
}

def path_to_top(c: Comment) -> list[str] {
    result: list[str] = [c.author];
    cur = c;
    parents = [cur <-:Reply:<-];
    while len(parents) > 0 {
        cur = parents[0];
        result.append(cur.author);
        parents = [cur <-:Reply:<-];
    }
    return result;
}

def late_replies(c: Comment, after: int) -> list[str] {
    return sorted([r.author for r in [c ->:Reply:at > after:->]]);
}

with entry:__main__ {
    llm.outputs = [
        Verdict(abusive=False, reason="Civil disagreement, no attack."),
        Verdict(abusive=True, reason="Contains personal insult."),
        Verdict(abusive=False, reason="Neutral follow-up question.")
    ];

    top = Comment(author="alice", text="I think the new policy is a mistake.");
    r1 = Comment(author="bob", text="You are an idiot for thinking that.");
    r2 = Comment(author="carol", text="Can you explain why you think so?");
    reply(top, r1, 1);
    reply(top, r2, 5);

    hidden = moderate(top);
    print("hidden authors:", hidden);
    print("visible count:", visible_count(top));
    print("path to top from carol's comment:", path_to_top(r2));
    print("late replies after minute 0:", late_replies(top, 0));
}
