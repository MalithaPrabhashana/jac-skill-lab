import from server.models { Person, Post, Job, Connected, Authored }
import from server.network {
    add_person, list_people, get_person, update_person, set_employer,
    connect_people, get_connections, suggest_people, add_post, get_feed,
    add_job, list_jobs, get_job, FeedItem
}
import from server.ai { rate_person_for_job, ask_about_network, FitRating }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
