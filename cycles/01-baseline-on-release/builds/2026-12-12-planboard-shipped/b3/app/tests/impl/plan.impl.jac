impl refused(change: Callable[[], None]) -> str {
    try {
        change();
    } except PlanError as e {
        return str(e);
    }
    return "";
}

impl reread(plan: Plan) -> Plan {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
    save(plan, path);
    return load(path);
}
