"""Pronet: a professional network app."""

import from store { PersonSummary, PersonView, add_person, list_people, get_person, remove_person,
                    connect, disconnect, set_job, colleagues, suggestions, degree }
import from feed { PostView, add_post, feed }
import from openings { JobSummary, JobView, add_job, list_jobs, get_job }
import from ai { Fit, job_fit, ask, search_people }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
