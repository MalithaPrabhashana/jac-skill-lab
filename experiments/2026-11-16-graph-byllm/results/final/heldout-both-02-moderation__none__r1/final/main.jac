import from jaclang.byllm.lib { MockLLM }

obj Verdict {
    has abusive: bool;
    has reason: str;
}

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
    Verdict(abusive=False, reason="Friendly, on-topic comment."),
    Verdict(abusive=False, reason="Friendly, on-topic comment."),
    Verdict(abusive=True, reason="Contains personal insults."),
]);

def reply(parent: Comment, child: Comment, at: int) -> None {
    parent +>:Reply(at=at):+> child;
}

"""Decide whether a forum comment is abusive."""
def judge(text: str) -> Verdict by llm();

sem Verdict.reason = "Short reason, under 15 words.";

walker ModerateWalker {
    has hidden_authors: list[str] = [];

    can start with Comment entry {
        if not here.hidden {
            verdict: Verdict = judge(here.text);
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
    w = ModerateWalker();
    top spawn w;
    return sorted(w.hidden_authors);
}

def visible_count(top: Comment) -> int {
    if top.hidden {
        return 0;
    }
    count: int = 1;
    for child in [top --> ] {
        count += visible_count(child);
    }
    return count;
}

def path_to_top(c: Comment) -> list[str] {
    result: list[str] = [c.author];
    current: Comment = c;
    parents = [current <-- ];
    while len(parents) > 0 {
        current = parents[0];
        result.append(current.author);
        parents = [current <-- ];
    }
    return result;
}

def late_replies(c: Comment, after: int) -> list[str] {
    result: list[str] = [];
    children = [c --> ];
    edges = [edge c --> ];
    i: int = 0;
    while i < len(children) {
        if edges[i].at > after {
            result.append(children[i].author);
        }
        i += 1;
    }
    return sorted(result);
}

with entry {
    top = Comment(author="alice", text="Welcome to the thread!");
    r1 = Comment(author="bob", text="Nice post!");
    r2 = Comment(author="carol", text="You are all idiots.");
    r3 = Comment(author="dave", text="I agree with you carol.");
    reply(top, r1, 1);
    reply(top, r2, 2);
    reply(r2, r3, 9);

    hidden = moderate(top);
    print("Hidden authors:", hidden);
    print("Visible count:", visible_count(top));
    print("Path to top from r1:", path_to_top(r1));
    print("Late replies to top after minute 0:", late_replies(top, 0));
}
