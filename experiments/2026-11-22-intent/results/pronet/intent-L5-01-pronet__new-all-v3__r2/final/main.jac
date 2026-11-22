import from network { Person, JobOpening, Suggestion, FeedItem, FitRating, add_person, list_people, get_person, update_person, connect_people, list_connections, suggest_people, add_post, list_feed, add_job, list_jobs, get_job, rate_person_for_job, ask_about_network }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
