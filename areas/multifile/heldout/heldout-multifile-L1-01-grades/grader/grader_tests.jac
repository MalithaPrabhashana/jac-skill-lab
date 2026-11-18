import from scoring.letters { Grade, Student, letter_for, honor_roll }
import from main { tally }

# Touching root keeps this file in the server codespace (jac 0.39.2 otherwise tries to link main.jac natively).
def _server_side() -> bool {
    return root is not None;
}

test "letter_for band edges" {
    assert letter_for(100) == Grade.A;
    assert letter_for(90) == Grade.A;
    assert letter_for(89) == Grade.B;
    assert letter_for(80) == Grade.B;
    assert letter_for(79) == Grade.C;
    assert letter_for(70) == Grade.C;
    assert letter_for(69) == Grade.D;
    assert letter_for(60) == Grade.D;
    assert letter_for(59) == Grade.F;
    assert letter_for(0) == Grade.F;
}

test "letter_for rejects points below 0" {
    raised = False;
    try {
        letter_for(-1);
    } except ValueError {
        raised = True;
    }
    assert raised;
}

test "letter_for rejects points above 100" {
    raised = False;
    try {
        letter_for(101);
    } except ValueError {
        raised = True;
    }
    assert raised;
}

test "honor_roll lists A students sorted" {
    cls = [
        Student(name="zed", points=99),
        Student(name="amy", points=90),
        Student(name="bob", points=89),
        Student(name="cat", points=40)
    ];
    assert honor_roll(cls) == ["amy", "zed"];
    assert honor_roll([Student(name="x", points=10)]) == [];
    assert honor_roll([]) == [];
}

test "tally counts with the shared Grade keys" {
    cls = [
        Student(name="a", points=95),
        Student(name="b", points=91),
        Student(name="c", points=75),
        Student(name="d", points=12)
    ];
    assert tally(cls) == {Grade.A: 2, Grade.C: 1, Grade.F: 1};
}

test "tally leaves out grades nobody got" {
    t = tally([Student(name="a", points=60)]);
    assert t == {Grade.D: 1};
    assert Grade.A not in t;
}

test "tally of nobody is empty" {
    assert tally([]) == {};
}

test "tally raises on out of range points" {
    raised = False;
    try {
        tally([Student(name="a", points=50), Student(name="b", points=120)]);
    } except ValueError {
        raised = True;
    }
    assert raised;
}
