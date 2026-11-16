import main;
import from jaclang.byllm.lib { MockLLM }
import from main { Level, Correction, Tutor }

def mock(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    main.llm = m;
    return m;
}

test "chat replies and the model knows language and level" {
    m = mock(["Habari!"]);
    t = Tutor(language="Swahili", level=Level.ADVANCED);
    assert t.chat("hello there") == "Habari!";
    sent = str(m.seen[0]);
    assert "Swahili" in sent and "ADVANCED" in sent and "hello there" in sent;
}

test "the second turn sees the first" {
    m = mock(["one", "two"]);
    t = Tutor(language="Dutch", level=Level.BEGINNER);
    t.chat("pelican-first-turn");
    t.chat("and then?");
    assert "pelican-first-turn" in str(m.seen[1]);
    assert "pelican-first-turn" in str(t.history);
}

test "two tutors keep separate conversations" {
    m = mock(["a", "b"]);
    t1 = Tutor(language="Greek", level=Level.BEGINNER);
    t2 = Tutor(language="Thai", level=Level.BEGINNER);
    t1.chat("walrus-only-for-greek");
    t2.chat("hi");
    assert "walrus-only-for-greek" not in str(m.seen[1]);
    assert "walrus-only-for-greek" not in str(t2.history);
}

test "correct returns the correction and leaves history alone" {
    m = mock(["hi", Correction(fixed="Ich bin muede.", mistakes=["verb", "spelling"]), "next"]);
    t = Tutor(language="German", level=Level.INTERMEDIATE);
    t.chat("start");
    before = len(t.history);
    c = t.correct("ich bin mude-badger");
    assert c.fixed == "Ich bin muede." and c.mistakes == ["verb", "spelling"];
    assert len(t.history) == before;
    t.chat("go on");
    assert "mude-badger" not in str(m.seen[2]);
}

test "correct is described to the model" {
    m = mock([Correction(fixed="x", mistakes=[])]);
    Tutor(language="Hindi", level=Level.BEGINNER).correct("x");
    assert "Correct the learner's sentence" in str(m.seen[0]).replace("\\'", "'");
}

test "mistakes_in totals one correction per sentence" {
    m = mock([
        Correction(fixed="a", mistakes=["m1"]),
        Correction(fixed="b", mistakes=[]),
        Correction(fixed="c", mistakes=["m2", "m3"])
    ]);
    t = Tutor(language="Polish", level=Level.BEGINNER);
    assert t.mistakes_in(["a", "b", "c"]) == 3;
    assert len(m.seen) == 3 and m.exhausted();
    assert t.history == [];
}

test "restart forgets the conversation" {
    m = mock(["a", "b"]);
    t = Tutor(language="Finnish", level=Level.BEGINNER);
    t.chat("moose-before-restart");
    t.restart();
    t.chat("fresh start");
    assert "moose-before-restart" not in str(m.seen[1]);
}
