test "two instances share one limit and each other's uploads" {
    server = built(project_home());
    c = check_shared(server, os.environ["NEOJAC_TEST_DIR"]);
    assert c.failed == [];
}

test "the standard plugins, for comparison, count and keep apart" {
    server = built(project_home());
    c = check_standard(server, os.environ["NEOJAC_TEST_DIR"]);
    assert c.failed == [];
}
