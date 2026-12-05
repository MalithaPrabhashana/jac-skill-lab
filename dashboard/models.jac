"""Types the dashboard's server sends to its client."""

obj RunRow {
    has exp: str = "",
        batch: str = "",
        name: str = "",
        task: str = "",
        arm: str = "",
        run: int = 0,
        level: str = "",
        status: str = "",
        passed: bool = False,
        tests_passed: int = 0,
        tests_total: int = 0,
        turns: int = 0,
        cost: float = 0.0,
        duration: int = 0,
        skills: list[str] = [],
        failed: list[str] = [],
        sandbox: str = "",
        model: str = "";
}

obj ArmStat {
    has arm: str = "",
        level: str = "",
        runs: int = 0,
        passes: int = 0,
        turns: float = 0.0,
        cost: float = 0.0,
        tests_passed: int = 0,
        tests_total: int = 0;
}

obj Batch {
    has name: str = "",
        planned: int = 0,
        done: int = 0,
        live: int = 0,
        status: str = "",
        spend: float = 0.0,
        arms: list[ArmStat] = [],
        levels: list[ArmStat] = [],
        plan_text: str = "",
        about: str = "",
        cut_reason: str = "",
        can_resume: bool = False;
}

obj Doc {
    has name: str = "",
        text: str = "";
}

obj ExpSummary {
    has name: str = "",
        batches: int = 0,
        planned: int = 0,
        done: int = 0,
        live: int = 0,
        spend: float = 0.0,
        updated: str = "",
        summary: str = "",
        final_note: str = "",
        final_arms: list[ArmStat] = [];
}

"""One app built in a package test, with the judge's verdict per check."""
obj PkgApp {
    has run: int = 0,
        dir: str = "",
        passed: int = 0,
        total: int = 0,
        served: bool = False,
        items: list[bool] = [],
        evidence: list[str] = [],
        opened: list[str] = [],
        cost: float = 0.0;
}

obj PkgSetup {
    has name: str = "",
        arm: str = "",
        skills: list[str] = [],
        preload: bool = False,
        added: list[str] = [],
        removed: list[str] = [],
        runs: int = 0,
        mean: float = 0.0,
        sd: float = 0.0,
        full: int = 0,
        served: int = 0,
        cost: float = 0.0,
        apps: list[PkgApp] = [];
}

obj PkgDiff {
    has a: str = "",
        b: str = "",
        points: int = 0,
        p: float = 1.0;
}

"""Per check (or group of checks): passes per setup, in setup order."""
obj PkgCheck {
    has id: int = 0,
        text: str = "",
        ids: list[int] = [],
        passed: list[int] = [],
        possible: list[int] = [];
}

obj PkgSection {
    has title: str = "",
        body: str = "";
}

"""A package test's report.json plus its FINDINGS.md, split into sections."""
obj PkgReport {
    has present: bool = False,
        headline: str = "",
        lead: str = "",
        task: str = "",
        task_area: str = "",
        task_name: str = "",
        models: list[str] = [],
        total_cost: float = 0.0,
        setups: list[PkgSetup] = [],
        diffs: list[PkgDiff] = [],
        checks: list[PkgCheck] = [],
        groups: list[PkgCheck] = [],
        findings: list[PkgSection] = [],
        notes: list[PkgSection] = [];
}

obj ExpDetail {
    has title: str = "",
        date: str = "",
        verdict: str = "",
        models: list[str] = [],
        done: int = 0,
        question: str = "",
        setup_md: str = "",
        result_md: str = "",
        pkg: PkgReport = PkgReport(),
        name: str = "",
        spend: float = 0.0,
        batches: list[Batch] = [],
        runs: list[RunRow] = [],
        docs: list[Doc] = [],
        intro: str = "",
        main_doc: Doc = Doc(),
        final_batches: list[str] = [],
        final_arms: list[ArmStat] = [],
        final_levels: list[ArmStat] = [];
}

obj Step {
    has n: int = 0,
        kind: str = "",
        text: str = "",
        outcome: str = "",
        ok: bool = True,
        denied: bool = False;
}

obj RunDetail {
    has row: RunRow = RunRow(),
        steps: list[Step] = [],
        files: list[str] = [],
        prompt: str = "";
}

obj TaskInfo {
    has kind: str = "",
        name: str = "",
        prompt: str = "",
        grader: str = "",
        checklist: str = "",
        broken: list[str] = [];
}

obj SkillVersion {
    has name: str = "",
        words: int = 0,
        text: str = "",
        same_as: str = "",
        live: bool = False;
}

"""An experiment that ran an area's tasks: how many runs, and its result in one line."""
obj AreaUse {
    has exp: str = "",
        runs: int = 0,
        forge: bool = False,
        note: str = "";
}

obj AreaSummary {
    has name: str = "",
        about: str = "",
        explore: int = 0,
        tuning: int = 0,
        heldout: int = 0,
        versions: list[str] = [],
        in_package: str = "",
        uses: int = 0;
}

obj AreaDetail {
    has about: str = "",
        uses: list[AreaUse] = [],
        name: str = "",
        docs: list[Doc] = [],
        tasks: list[TaskInfo] = [],
        skills: list[SkillVersion] = [];
}

obj ForgeRun {
    has id: str = "",
        status: str = "",
        score: str = "",
        turns: int = 0,
        cost: float = 0.0,
        batch: str = "",
        name: str = "",
        phase: str = "",
        checks: list[str] = [],
        judge_cost: float = 0.0,
        build_ok: str = "";
}

obj ForgeNow {
    has who: str = "",
        what: str = "",
        started: str = "",
        mins: int = 0,
        last: str = "",
        quiet: int = -1,
        ref: str = "";
}

obj ForgeLane {
    has area: str = "",
        name: str = "",
        test_status: str = "",
        test_note: str = "",
        runs: list[ForgeRun] = [],
        scored: bool = False,
        mean: float = 0.0,
        full: int = 0,
        picked: bool = False,
        attempts: int = 0,
        rejected: int = 0,
        cost: float = 0.0,
        ask: str = "",
        checklist: list[str] = [],
        gate_note: str = "",
        infra: int = 0,
        lost: int = 0,
        tries_log: list[str] = [],
        writer_cost: float = 0.0,
        check_cost: float = 0.0;
}

obj ForgeStage {
    has name: str = "",
        status: str = "";
}

obj ForgeEvent {
    has t: str = "",
        text: str = "",
        tone: str = "",
        kind: str = "row",
        area: str = "",
        result: str = "",
        took: str = "",
        cost: str = "";
}

obj ForgeDecision {
    has id: str = "",
        title: str = "",
        status: str = "",
        kind: str = "",
        t: str = "",
        exp: str = "",
        data_text: str = "",
        note: str = "",
        verdict: str = "",
        recommend: str = "",
        skill_link: str = "";
}

obj SkillNode {
    has id: str = "",
        name: str = "",
        layer: str = "",
        version: str = "",
        words: int = 0,
        path: str = "",
        status: str = "",
        text: str = "",
        drafts: list[str] = [];
}

obj SkillsView {
    has tasks: list[SkillNode] = [],
        areas: list[SkillNode] = [],
        links: list[str] = [];
}

obj ForgeVersion {
    has version: str = "",
        words: int = 0,
        full: int = 0,
        runs: int = 0,
        mean: float = 0.0,
        loaded: int = 0,
        best: bool = False;
}

obj ForgeView {
    has spend_parts: list[str] = [],
        exp: str = "",
        names: list[str] = [],
        status: str = "",
        stage: str = "",
        spent: float = 0.0,
        budget: float = 0.0,
        student: str = "",
        runs_per: int = 0,
        stages: list[ForgeStage] = [],
        lanes: list[ForgeLane] = [],
        pick: str = "",
        versions: list[ForgeVersion] = [],
        fix_rows: list[ForgeLane] = [],
        now: list[ForgeNow] = [],
        decisions: list[ForgeDecision] = [],
        events: list[ForgeEvent] = [],
        report_md: str = "",
        interventions: str = "",
        areas_total: int = 0,
        started: str = "",
        restarts: int = 0,
        rejected_total: int = 0,
        areas_all: list[str] = [],
        verdict: str = "",
        verdict_reason: str = "",
        final_runs: int = 0;
}
