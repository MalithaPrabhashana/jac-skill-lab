"""Pronet - entry point."""

import from store {
    Person, Knows, Company, WorksAt, PersonSummary, PersonView,
    add_person, list_people, get_person, remove_person,
    connect, disconnect, set_job, colleagues, suggestions, degree
}
import from feed { Post, Wrote, PostView, add_post, feed }
import from openings { Job, JobSummary, JobView, add_job, list_jobs, get_job }
import from ai { Fit, job_fit, ask, search_people }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
