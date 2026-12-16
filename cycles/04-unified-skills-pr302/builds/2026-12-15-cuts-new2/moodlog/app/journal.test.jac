test "an entry is saved, listed newest first and filtered by tag" {
    for e in [root --> [?:Entry]] {
        delete_entry(jid(e));
    }
    a = save_entry("", "2026-12-01", 4, ["Work", " #walk ", "work"], "**good** day");
    b = save_entry("", "2026-12-03", 2, ["sleep"], "tired");
    assert a.tags == ["walk", "work"];
    days = [v.day for v in list_entries()];
    assert days == ["2026-12-03", "2026-12-01"];
    assert [v.day for v in list_entries("WORK")] == ["2026-12-01"];
    assert list_entries("nothing") == [];
    assert all_tags() == ["sleep", "walk", "work"];
    assert get_entry(b.id).note == "tired";
}

test "an edit changes the entry and drops tags no entry carries" {
    for e in [root --> [?:Entry]] {
        delete_entry(jid(e));
    }
    a = save_entry("", "2026-11-01", 3, ["old"], "x");
    edited = save_entry(a.id, "2026-11-02", 5, ["new"], "y");
    assert edited.id == a.id;
    assert edited.day == "2026-11-02" and edited.mood == 5 and edited.note == "y";
    assert all_tags() == ["new"];
    assert len(list_entries()) == 1;
}

test "bad input and a second entry for a day are refused" {
    for e in [root --> [?:Entry]] {
        delete_entry(jid(e));
    }
    save_entry("", "2026-10-10", 3, [], "");
    refused: list[str] = [];
    for (day, mood) in [("2026-10-10", 3), ("2026-02-30", 3), ("soon", 3), ("2026-10-11", 6)] {
        try {
            save_entry("", day, mood, [], "");
        } except RemoteRejected as err {
            refused.append(err.detail);
        }
    }
    assert len(refused) == 4;
    assert "already have an entry" in refused[0];
    try {
        get_entry("no-such-id");
        assert False;
    } except RemoteRejected {
        assert True;
    }
}

test "deleting removes the entry and its unused tags" {
    for e in [root --> [?:Entry]] {
        delete_entry(jid(e));
    }
    a = save_entry("", "2026-09-09", 1, ["gone"], "");
    assert delete_entry(a.id);
    assert list_entries() == [];
    assert all_tags() == [];
}

test "entry_days maps each day that has an entry to its id" {
    for e in [root --> [?:Entry]] {
        delete_entry(jid(e));
    }
    a = save_entry("", "2026-08-01", 3, [], "");
    b = save_entry("", "2026-08-03", 4, [], "");
    assert entry_days() == {"2026-08-01": a.id, "2026-08-03": b.id};
}
