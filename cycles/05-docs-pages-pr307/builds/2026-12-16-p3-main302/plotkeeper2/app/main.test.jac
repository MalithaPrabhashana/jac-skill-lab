import os;

def parsed_status(argv: list[str]) -> int {
    try {
        build_parser().parse_args(argv);
    } except SystemExit as e {
        return int(e.code);
    }
    return 0;
}

test "a wrong command line is status 2" {
    assert parsed_status(["bogus"]) == 2;
    assert parsed_status([]) == 2;
    assert parsed_status(["plant"]) == 2;
    assert parsed_status(["add-bed", "bed 1", "lots"]) == 2;
    assert parsed_status(["pair", "basil", "loves", "tomato"]) == 2;
    assert parsed_status(["plant", "bed 1", "tomato", "3"]) == 0;
}

test "help explains the program and each command, with status 0" {
    assert parsed_status(["--help"]) == 0;
    assert parsed_status(["impact", "--help"]) == 0;
    text = build_parser().format_help();
    for word in ["beds", "plant", "water", "harvest", "fits", "impact", "chat", "exit status"] {
        assert word in text, word;
    }
}

test "the commands read and change the garden and keep it" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "cli.json");
    if os.path.exists(path) {
        os.remove(path);
    }
    p = build_parser();
    load_garden(path);
    run_command(p.parse_args(["add-bed", "bed 1", "5"]), path);
    run_command(p.parse_args(["plant", "1", "tomatoes", "2", "--on", "2026-05-01"]), path);
    load_garden(path);
    assert "bed 1: 2 of 5 places used" in run_command(p.parse_args(["beds"]), path);
    assert "tomato" in run_command(p.parse_args(["water", "--on", "2026-05-04"]), path);
    assert "basil" in run_command(p.parse_args(["fits", "bed 1"]), path);
    try {
        run_command(p.parse_args(["plant", "bed 1", "fennel"]), path);
        assert False, "fennel beside the tomatoes";
    } except Refused {}
    try {
        run_command(p.parse_args(["fits", "bed 7"]), path);
        assert False, "a bed that is not there";
    } except UnknownName {}
    try {
        run_command(p.parse_args(["water", "--on", "soon"]), path);
        assert False, "a date that is no date";
    } except BadValue {}
}
