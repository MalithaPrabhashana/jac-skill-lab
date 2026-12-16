import io;
import os;
import sys;

def run(*args: str) -> tuple[int, str];

def begin;

test "commands answer from the plan file" {
    begin();
    assert run("blocked-by", "Pour") == (0, "1 step away  Dig  task  3 working days  lead Ann\n");
    assert "    open  Dig  gap 2 working days  cure\n" in run("show", "Pour")[1];
    assert "    lead  Dig\n" in run("person", "Ann")[1];
    assert "    Ann  leads 1 open item\n" in run("team", "Core")[1];
    assert run("check")[0] == 0;
    text = run("schedule", "--if", "Dig+2")[1];
    assert "The project finishes on 2026-01-15, 2 working days later than 2026-01-13." in text;
}

test "the exit status says who is wrong" {
    begin();
    assert run("show", "Roof")[0] == 1;
    assert run("wait", "Dig", "Pour")[0] == 1;
    assert run("init", "P", "--start", "2026-01-05")[0] == 1;
    for line in [
        "",
        "bogus",
        "show",
        "add-task X",
        "add-task X --estimate 0",
        "schedule --if Dig",
        "add-holiday soon",
    ] {
        assert run(*line.split())[0] == 2, line;
    }
}

test "every command explains itself" {
    (status, text) = run("--help");
    assert status == 0;
    for name in ["init", "wait", "blocked-by", "impact", "ready", "unowned", "schedule", "check"] {
        assert name in text;
        assert run(name, "--help")[0] == 0;
    }
}
