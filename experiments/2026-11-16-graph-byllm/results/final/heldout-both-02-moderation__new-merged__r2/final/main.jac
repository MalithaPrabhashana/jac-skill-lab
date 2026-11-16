import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[]);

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

def reply(parent: Comment, child: Comment, at: int) -> None {
    parent +>:Reply(at=at):+> child;
}

def judge(text: str) -> Verdict by llm();
sem judge = "Decide whether a forum comment is abusive.";
sem judge.text = "The forum comment text.";
sem Verdict.reason = "Short reason, under 15 words.";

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
            skip;
        }
        visit [here ->:Reply:->];
    }
}

def moderate(top: Comment) -> list[str] {
    w = Moderator();
    top spawn w;
    return sorted(w.hidden_authors);
}

def visible_count(top: Comment) -> int {
    count = 0;
    stack: list[Comment] = [top];
    while len(stack) > 0 {
        cur = stack.pop();
        if cur.hidden {
            continue;
        }
        count += 1;
        for k in [cur ->:Reply:->] {
            stack.append(k);
        }
    }
    return count;
}

def path_to_top(c: Comment) -> list[str] {
    result: list[str] = [c.author];
    cur = c;
    while True {
        parents = [cur <-:Reply:<-];
        if len(parents) == 0 {
            break;
        }
        cur = parents[0];
        result.append(cur.author);
    }
    return result;
}

def late_replies(c: Comment, after: int) -> list[str] {
    kids = [c ->:Reply:at > after:->];
    return sorted([k.author for k in kids]);
}

with entry:__main__ {
    llm.outputs = [
        Verdict(abusive=False, reason=""),
        Verdict(abusive=False, reason=""),
        Verdict(abusive=True, reason="Insulting language toward other users"),
        Verdict(abusive=False, reason="")
    ];

    top = Comment(author="alice", text="Welcome everyone, glad to have you here");
    r1 = Comment(author="bob", text="This is great, thanks for setting this up");
    r2 = Comment(author="eve", text="You are all idiots and should leave");
    r2a = Comment(author="frank", text="lol so true");
    r1a = Comment(author="carol", text="Thanks bob, appreciate it");

    reply(top, r1, 1);
    reply(top, r2, 2);
    reply(r2, r2a, 3);
    reply(r1, r1a, 5);

    hidden_now = moderate(top);
    print("hidden by this call:", hidden_now);
    print("visible count:", visible_count(top));
    print("path to top from r1a:", path_to_top(r1a));
    print("late replies to top after minute 1:", late_replies(top, 1));
}
