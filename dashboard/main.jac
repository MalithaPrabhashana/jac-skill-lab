"""jac-skill-lab dashboard: a read-only view of experiments, runs, areas and skills.

Start it with lab/dashboard.sh (serves on http://localhost:8800).
"""

import from api {
    list_experiments, get_experiment, get_run, get_run_file, list_areas, get_area,
    stop_batch, resume_batch, get_forge, forge_control, list_decisions, decide, get_skills, get_now_log
}

import ".styles.global.css";
import from .ui.App { DashboardApp }

def:pub app -> JsxElement {
    <DashboardApp/>
}
