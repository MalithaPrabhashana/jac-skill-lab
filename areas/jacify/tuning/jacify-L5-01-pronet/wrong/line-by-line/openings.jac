"""Job openings, as SQL on the store's connection."""

import from store { q, owner }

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

def job_row(job_id: str) -> any {
    if not job_id.isdigit() {
        return None;
    }
    rows = q("SELECT id, title, company, description FROM jobs WHERE id = ? AND owner = ?", (int(job_id), owner()));
    return rows[0] if len(rows) > 0 else None;
}

def lower_title(r: any) -> str {
    return r[1].lower();
}

def:protect add_job(title: str, company: str, description: str) -> JobSummary | None {
    t = title.strip();
    c = company.strip();
    if t == "" or c == "" {
        return None;
    }
    q("INSERT INTO jobs (owner, title, company, description) VALUES (?, ?, ?, ?)", (owner(), t, c, description.strip()));
    new_id = q("SELECT max(id) FROM jobs WHERE owner = ?", (owner(),))[0][0];
    return JobSummary(id=str(new_id), title=t);
}

def:protect list_jobs -> list[JobSummary] {
    rows = q("SELECT id, title FROM jobs WHERE owner = ?", (owner(),));
    return [JobSummary(id=str(r[0]), title=r[1]) for r in sorted(rows, key=lower_title)];
}

def:protect get_job(job_id: str) -> JobView | None {
    r = job_row(job_id);
    if r is None {
        return None;
    }
    return JobView(id=str(r[0]), title=r[1], company=r[2], description=r[3]);
}
