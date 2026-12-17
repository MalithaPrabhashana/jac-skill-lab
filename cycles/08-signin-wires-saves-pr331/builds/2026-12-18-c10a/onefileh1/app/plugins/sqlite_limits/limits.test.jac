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
    w = SqliteLimits(longest_wait=30);
    w.open(TestHost());
    assert [w.consume("try", "amy", 2, 60) for i in range(3)] == [0, 0, 30];
}

test "the default file is shared.db in the data directory" {
    w = SqliteLimits();
    w.open(TestHost());
    assert w.consume("try", "amy", 1, 60) == 0;
    assert os.path.exists(os.path.join(os.environ["NEOJAC_TEST_DIR"], "shared.db"));
}

test "two instances on one file share one count" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "limits.db");
    a = SqliteLimits(path=path);
    a.open(TestHost());
    b = SqliteLimits(path=path);
    b.open(TestHost());
    assert a.consume("post", "amy", 2, 60) == 0;
    assert b.consume("post", "amy", 2, 60) == 0;
    assert a.consume("post", "amy", 2, 60) > 0;
    assert b.consume("post", "amy", 2, 60) > 0;
}

test "actors and scopes count apart" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "apart.db");
    a = SqliteLimits(path=path);
    a.open(TestHost());
    b = SqliteLimits(path=path);
    b.open(TestHost());
    assert a.consume("post", "amy", 1, 60) == 0;
    assert b.consume("post", "bo", 1, 60) == 0;
    assert b.consume("login", "amy", 1, 60) == 0;
    assert a.consume("post", "amy", 1, 60) > 0;
}

test "a window that has passed starts again" {
    w = SqliteLimits();
    w.open(TestHost());
    assert w.consume("burst", "amy", 1, 1) == 0;
    assert w.consume("burst", "amy", 1, 1) > 0;
    time.sleep(1.1);
    assert w.consume("burst", "amy", 1, 1) == 0;
}
