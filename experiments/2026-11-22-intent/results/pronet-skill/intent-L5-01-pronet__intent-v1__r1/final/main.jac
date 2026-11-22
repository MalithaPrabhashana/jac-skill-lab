import from store {
    Person, Post, JobOpening,
    add_person, list_people, get_person, update_person,
    connectable_people, connect_people, add_post,
    list_jobs, add_job, get_job
}
import from queries { Suggestion, connections, suggestions, feed }
import from ai { FitRating, rate_fit, ask_network }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
