import from lab { ArmStat, Batch, RunRow, ExpSummary, ExpDetail, SkillInfo,
    list_experiments, get_experiment, list_areas, list_skills, stop_batch, resume_batch }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
