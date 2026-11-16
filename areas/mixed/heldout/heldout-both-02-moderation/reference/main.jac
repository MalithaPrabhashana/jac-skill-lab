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

def judge(text: str) -> Verdict by llm();
sem judge = "Decide whether a forum comment is abusive.";
sem judge.text = "The comment text.";

walker Moderator {
    has removed: list[str] = [];

    can check with Comment entry {
        if here.hidden {
            return;
        }
        v = judge(here.text);
        if v.abusive {
            here.hidden = True;
            here.reason = v.reason;
            self.removed.append(here.author);
            return;
        }
        visit [here ->:Reply:->];
    }
}

walker Counter {
    has shown: int = 0;

    can count with Comment entry {
        if here.hidden {
            return;
        }
        self.shown += 1;
        visit [here ->:Reply:->];
    }
}

def reply(parent: Comment, child: Comment, at: int) -> None {
    parent +>:Reply(at=at):+> child;
}

def moderate(top: Comment) -> list[str] {
    w = Moderator();
    top spawn w;
    return sorted(w.removed);
}

def visible_count(top: Comment) -> int {
    w = Counter();
    top spawn w;
    return w.shown;
}

def path_to_top(c: Comment) -> list[str] {
    out: list[str] = [c.author];
    cur = c;
    parents = [cur <-:Reply:<-];
    while parents {
        cur = parents[0];
        out.append(cur.author);
        parents = [cur <-:Reply:<-];
    }
    return out;
}

def late_replies(c: Comment, after: int) -> list[str] {
    return sorted([r.author for r in [c ->:Reply:at > after:->]]);
}

with entry:__main__ {
    top = Comment(author="ann", text="Nice post");
    rude = Comment(author="bob", text="You are an idiot");
    reply(top, rude, 5);
    llm.outputs = [Verdict(abusive=False, reason="polite"), Verdict(abusive=True, reason="insult")];
    print(moderate(top), visible_count(top), path_to_top(rude));
}
