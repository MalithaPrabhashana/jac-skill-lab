import from models { Person, add_person, list_people, get_person, update_person }
import from models { Connects, Suggestion, connect_people, list_connections, suggest_people }
import from models { Post, FeedItem, add_post, list_posts, get_feed }
import from models { Job, add_job, list_jobs, get_job }
import from models { FitRating, rate_fit, ask_network }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
