import from store { add_person, list_people, get_person, remove_person, connect, disconnect, set_job,
                    colleagues, suggestions, degree }
import from feed { add_post, feed }
import from openings { add_job, list_jobs, get_job }
import from ai { job_fit, ask, search_people }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
