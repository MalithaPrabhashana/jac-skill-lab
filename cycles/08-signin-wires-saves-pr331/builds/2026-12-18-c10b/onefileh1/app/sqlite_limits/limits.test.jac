import os;
import time;
import from common.contract { Host, Secret }

obj TestHost(Host) {
    def data_dir -> str {
        return os.environ["NEOJAC_TEST_DIR"];
    }

    def upgraded(what: str) {}

    def secret(s: Secret) -> str {
        return "";
    }
}

test "a third call in one window waits" {
    w = SqliteLimits();
    w.open(TestHost());
    got = [w.consume("try", "amy", 2, 60) for i in range(3)];
    assert got[0] == 0 and got[1] == 0, f"got {got}";
    assert 0 < got[2] <= 61, f"got {got}";
}

test "the window passes and the next call is allowed" {
    w = SqliteLimits();
    w.open(TestHost());
    assert w.consume("try", "amy", 1, 1) == 0;
    assert w.consume("try", "amy", 1, 1) > 0;
    time.sleep(1.2);
    assert w.consume("try", "amy", 1, 1) == 0;
}

test "two instances on one file share one count" {
    first = SqliteLimits();
    first.open(TestHost());
    second = SqliteLimits();
    second.open(TestHost());
    assert first.consume("try", "amy", 2, 60) == 0;
    assert second.consume("try", "amy", 2, 60) == 0;
    assert first.consume("try", "amy", 2, 60) > 0, "the second instance's use was not counted";
    assert second.consume("try", "amy", 2, 60) > 0;
}

test "a count is kept across a reopen" {
    first = SqliteLimits();
    first.open(TestHost());
    assert first.consume("try", "amy", 1, 60) == 0;
    later = SqliteLimits();
    later.open(TestHost());
    assert later.consume("try", "amy", 1, 60) > 0;
}

test "scopes and actors are counted apart" {
    w = SqliteLimits();
    w.open(TestHost());
    assert w.consume("mail", "amy", 1, 60) == 0;
    assert w.consume("login", "amy", 1, 60) == 0;
    assert w.consume("mail", "bo", 1, 60) == 0;
    assert w.consume("mail", "amy", 1, 60) > 0;
}

test "a path given is the file used" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "elsewhere", "limits.db");
    w = SqliteLimits(path=path);
    w.open(TestHost());
    assert w.consume("try", "amy", 1, 60) == 0;
    assert os.path.exists(path), "the file was not made where the path says";
}
