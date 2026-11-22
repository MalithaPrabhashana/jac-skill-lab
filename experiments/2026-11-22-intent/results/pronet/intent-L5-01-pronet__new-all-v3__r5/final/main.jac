import from network {
    Person, Post, Job, Suggestion, FeedItem,
    add_person, list_people, get_person, update_person,
    connect_people, connections_of, suggestions_for,
    add_post, feed_for,
    add_job, list_jobs, get_job
}
import from ai { FitRating, rate_fit, ask_about_network }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
