test "tags are trimmed, lowercased, unhashed and deduplicated" {
    assert clean_tags([" Work", "#run", "work ", "", "#"]) == ["work", "run"];
}

test "too many tags are refused" {
    refused = False;
    try {
        clean_tags([f"t{i}" for i in range(13)]);
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
}

test "a day must be an ISO date" {
    assert clean_day(" 2026-12-05 ") == "2026-12-05";
    refused = False;
    try {
        clean_day("05/12/2026");
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
}

test "a mood is 1 to 5" {
    assert clean_mood(1) == 1 and clean_mood(5) == 5;
    refused = False;
    try {
        clean_mood(0);
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
}
