import from server.network {
    Person, Post, JobOpening,
    list_people, get_person, my_person, ensure_my_person, update_my_person,
    connect_people, connections_of, suggestions_for, feed_for,
    create_post, posts_of,
    list_jobs, get_job, create_job
}
import from server.ai { FitRating, rate_fit, ask_about_my_network }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}
