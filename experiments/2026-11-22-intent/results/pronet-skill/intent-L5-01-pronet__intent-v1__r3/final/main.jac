import from store.people { Person, add_person, list_people, get_person, update_person, connect_people, connections_of, suggestions_for, Suggestion }
import from store.posts { Post, FeedItem, add_post, feed_for }
import from store.jobs { JobOpening, add_job, list_jobs, get_job }
import from store.ai { FitRating, rate_person_for_job, ask_about_network }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
