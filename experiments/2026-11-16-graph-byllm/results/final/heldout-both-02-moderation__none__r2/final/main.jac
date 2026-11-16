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

glob llm = MockLLM(outputs=[
    Verdict(abusive=False, reason="Friendly, on-topic reply."),
    Verdict(abusive=False, reason="Polite disagreement."),
    Verdict(abusive=True, reason="Contains a direct personal insult."),
    Verdict(abusive=False, reason="Constructive feedback."),
]);

def judge(text: str) -> Verdict by llm();
sem judge = "Decide whether a forum comment is abusive.";

def reply(parent: Comment, child: Comment, at: int) -> None {
    parent +>:Reply(at=at):+> child;
}

walker Moderator {
    has hidden_authors: list[str] = [];

    can judge_comment with Comment entry {
        if not here.hidden {
            verdict = judge(here.text);
            if verdict.abusive {
                here.hidden = True;
                here.reason = verdict.reason;
                self.hidden_authors.append(here.author);
            } else {
                visit [-->];
            }
        }
    }
}

def moderate(top: Comment) -> list[str] {
    result = top spawn Moderator();
    return sorted(result.hidden_authors);
}

def visible_count(top: Comment) -> int {
    count = 0;
    stack = [top];
    while len(stack) > 0 {
        cmt = stack.pop();
        if not cmt.hidden {
            count += 1;
            for child in [cmt --> ] {
                stack.append(child);
            }
        }
    }
    return count;
}

def path_to_top(c: Comment) -> list[str] {
    path = [c.author];
    cur = c;
    parents = [cur <--];
    while len(parents) > 0 {
        cur = parents[0];
        path.append(cur.author);
        parents = [cur <--];
    }
    return path;
}

def late_replies(c: Comment, after: int) -> list[str] {
    kids = [c ->:Reply:at > after:->];
    authors = [];
    for k in kids {
        authors.append(k.author);
    }
    return sorted(authors);
}

with entry {
    top = Comment(author="alice", text="What do people think about this policy?");
    bob = Comment(author="bob", text="I think it's a reasonable approach.");
    carol = Comment(author="carol", text="You are an idiot for suggesting that.");
    dave = Comment(author="dave", text="Here is some constructive feedback on it.");
    eve = Comment(author="eve", text="I agree with carol completely.");

    reply(top, bob, 1);
    reply(top, carol, 2);
    reply(bob, dave, 5);
    reply(carol, eve, 6);

    hidden = moderate(top);
    print("hidden authors:", hidden);
    print("visible count:", visible_count(top));
    print("path to top from dave:", path_to_top(dave));
    print("late replies to top after minute 1:", late_replies(top, 1));
}
