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
    Verdict(abusive=False, reason="Friendly greeting, no issue."),
    Verdict(abusive=False, reason="Civil disagreement, not abusive."),
    Verdict(abusive=False, reason="Positive compliment."),
    Verdict(abusive=True, reason="Personal insult directed at user."),
]);

def judge(text: str) -> Verdict by llm();
sem judge = "Decide whether a forum comment is abusive.";
sem judge.text = "The forum comment's text to evaluate.";

walker Moderate {
    has hidden_authors: list[str] = [];

    can moderate_comment with Comment entry {
        if not here.hidden {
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
}

def moderate(top: Comment) -> list[str] {
    w = top spawn Moderate();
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
    result = [c.author];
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
    reps = [c ->:Reply:at > after:->];
    return sorted([r.author for r in reps]);
}

with entry:__main__ {
    c1 = Comment(author="alice", text="Welcome everyone!");
    c2 = Comment(author="bob", text="I disagree with this.");
    c3 = Comment(author="carol", text="You are an idiot.");
    c4 = Comment(author="dave", text="lol same");
    c5 = Comment(author="eve", text="Nice point, thanks.");

    reply(c1, c2, 5);
    reply(c2, c3, 10);
    reply(c3, c4, 15);
    reply(c1, c5, 20);

    hidden = moderate(c1);
    print("Hidden authors:", hidden);
    print("Visible count:", visible_count(c1));
    print("Path to top from c4:", path_to_top(c4));
    print("Late replies to c1 after 10:", late_replies(c1, 10));
}
