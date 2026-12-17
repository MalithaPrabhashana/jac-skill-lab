import os;
import sqlite3;

test "a second open keeps the first one's rows and makes no table twice" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "shared.db");
    tables = ["create table if not exists t (x integer not null)"];
    a = open_shared(path, tables);
    a.execute("insert into t (x) values (1)");
    b = open_shared(path, tables);
    assert b.execute("select count(*) from t").fetchone()[0] == 1;
    b.execute("insert into t (x) values (2)");
    assert a.execute("select count(*) from t").fetchone()[0] == 2;
    a.close();
    b.close();
}

test "a failed table leaves nothing written" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "failed.db");
    try {
        open_shared(path, ["create table if not exists t (x integer)", "not sql at all"]);
        assert False, "no error";
    } except sqlite3.OperationalError {}
    db = open_shared(path, ["create table if not exists t (x integer)"]);
    assert db.execute("select count(*) from sqlite_master").fetchone()[0] == 1;
    db.close();
}
