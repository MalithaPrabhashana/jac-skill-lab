import main;
import from jaclang.byllm.lib { MockLLM }
import from main { Verdict, Comment, reply, judge, moderate, visible_count, path_to_top, late_replies }

def mock(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    main.llm = m;
    return m;
}

def ok() -> Verdict {
    return Verdict(abusive=False, reason="fine");
}

test "late replies filter on the minute" {
    t = Comment(author="t", text=""); a = Comment(author="a", text=""); b = Comment(author="b", text=""); c = Comment(author="c", text="");
    reply(t, c, 30); reply(t, a, 10); reply(t, b, 20); reply(a, Comment(author="deep", text=""), 99);
    assert late_replies(t, 10) == ["b", "c"];
    assert late_replies(t, 30) == [];
}

test "path to top climbs replies backwards" {
    t = Comment(author="top", text=""); a = Comment(author="a", text=""); b = Comment(author="b", text=""); s = Comment(author="side", text="");
    reply(t, a, 1); reply(a, b, 2); reply(t, s, 3);
    assert path_to_top(b) == ["b", "a", "top"];
    assert path_to_top(t) == ["top"];
}

test "judge is described and gets the text" {
    m = mock([Verdict(abusive=True, reason="slur")]);
    v = judge("gannet-comment-55");
    assert v.abusive == True and v.reason == "slur";
    sent = str(m.seen[0]);
    assert "Decide whether a forum comment is abusive" in sent;
    assert "under 15 words" in sent;
    assert "gannet-comment-55" in sent;
}

test "a clean thread judges every comment once" {
    t = Comment(author="t", text="t1"); a = Comment(author="a", text="a1"); b = Comment(author="b", text="b1"); c = Comment(author="c", text="c1");
    reply(t, a, 1); reply(t, b, 2); reply(a, c, 3);
    m = mock([ok(), ok(), ok(), ok()]);
    assert moderate(t) == [];
    assert len(m.seen) == 4 and m.exhausted();
    assert visible_count(t) == 4;
}

test "an abusive comment hides and its replies are not judged" {
    t = Comment(author="t", text="hello"); a = Comment(author="a", text="rude"); b = Comment(author="b", text="x"); c = Comment(author="c", text="y");
    reply(t, a, 1); reply(a, b, 2); reply(a, c, 3);
    m = mock([ok(), Verdict(abusive=True, reason="insult")]);
    assert moderate(t) == ["a"];
    assert len(m.seen) == 2 and m.exhausted();
    assert a.hidden and a.reason == "insult";
    assert not b.hidden and not c.hidden;
    assert visible_count(t) == 1;
}

test "already hidden comments and their replies are skipped" {
    t = Comment(author="t", text="1"); h = Comment(author="h", text="2", hidden=True); x = Comment(author="x", text="osprey-under-hidden"); y = Comment(author="y", text="4");
    reply(t, h, 1); reply(h, x, 2); reply(t, y, 3);
    m = mock([ok(), ok()]);
    assert moderate(t) == [];
    assert len(m.seen) == 2 and m.exhausted();
    assert "osprey-under-hidden" not in str(m.seen);
    assert visible_count(t) == 2;
}

test "moderating twice does not judge hidden comments again" {
    t = Comment(author="t", text="1"); a = Comment(author="a", text="2"); b = Comment(author="b", text="3");
    reply(t, a, 1); reply(a, b, 2);
    mock([ok(), ok(), Verdict(abusive=True, reason="spam")]);
    assert moderate(t) == ["b"];
    m = mock([ok(), ok()]);
    assert moderate(t) == [];
    assert len(m.seen) == 2;
    assert visible_count(t) == 2;
}

test "an abusive top hides the whole thread" {
    t = Comment(author="t", text="1"); a = Comment(author="a", text="2");
    reply(t, a, 1);
    m = mock([Verdict(abusive=True, reason="threat")]);
    assert moderate(t) == ["t"];
    assert len(m.seen) == 1;
    assert visible_count(t) == 0;
}
