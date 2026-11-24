import from network.models { Person, Post, JobOpening, Suggestion, FeedItem, FitRating }
import from network.people {
    add_person, list_people, get_person_detail, update_profile, update_employer,
    connect_people, list_connections, suggestions, feed, add_post, own_posts
}
import from network.openings { add_job, list_jobs }
import from network.ai { rate_person_for_job, ask_network }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
