import from store {
    Person, JobOpening, PersonSummary, FeedItem, Suggestion,
    add_person, list_people, get_person, update_work,
    connect_people, list_connections, suggestions,
    write_post, feed,
    add_job, list_jobs, get_job,
    rate_person_for_job, ask_about_network
}
import from ai { FitRating }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
