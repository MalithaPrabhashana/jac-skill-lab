"""Job openings, from the Python data layer."""

import pronet_store;
import from store { owner }

obj JobSummary {
    has id: str = "",
        title: str = "";
}

obj JobView {
    has id: str = "",
        title: str = "",
        company: str = "",
        description: str = "";
}

def:protect add_job(title: str, company: str, description: str) -> JobSummary | None {
    d: any = pronet_store.add_job(owner(), title, company, description);
    return None if d is None else JobSummary(id=d["id"], title=d["title"]);
}

def:protect list_jobs -> list[JobSummary] {
    rows: any = pronet_store.list_jobs(owner());
    return [JobSummary(id=d["id"], title=d["title"]) for d in rows];
}

def:protect get_job(job_id: str) -> JobView | None {
    d: any = pronet_store.get_job(owner(), job_id);
    if d is None {
        return None;
    }
    return JobView(id=d["id"], title=d["title"], company=d["company"], description=d["description"]);
}
