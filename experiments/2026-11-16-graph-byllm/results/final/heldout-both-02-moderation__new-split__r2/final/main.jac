import from jaclang.byllm.lib { MockLLM }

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

glob llm = MockLLM(outputs=[
    Verdict(abusive=False, reason="Friendly greeting."),
    Verdict(abusive=False, reason="Positive and polite."),
    Verdict(abusive=True, reason="Insulting and hostile language."),
    Verdict(abusive=False, reason="Polite question.")
]);

def judge(text: str) -> Verdict by llm();
sem judge = "Decide whether a forum comment is abusive.";

walker Moderate {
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
    return sorted([child.author for child in [c ->:Reply:at > after:->]]);
}

with entry:__main__ {
    top = Comment(author="alice", text="Welcome everyone!");
    reply1 = Comment(author="bob", text="This is great, thanks!");
    reply2 = Comment(author="carol", text="You are all idiots, shut up.");
    reply2a = Comment(author="dave", text="I agree with carol");
    reply3 = Comment(author="erin", text="Can you explain more?");

    reply(top, reply1, 5);
    reply(top, reply2, 10);
    reply(reply2, reply2a, 12);
    reply(top, reply3, 15);

    hidden = moderate(top);
    print("hidden authors:", hidden);
    print("visible count:", visible_count(top));
    print("path to top from dave's reply:", path_to_top(reply2a));
    print("late replies to top after minute 7:", late_replies(top, 7));
}
