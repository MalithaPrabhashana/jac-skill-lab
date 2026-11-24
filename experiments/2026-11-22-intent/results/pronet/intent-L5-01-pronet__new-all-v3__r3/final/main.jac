import from models.person { Person, Post, SuggestionItem, FeedItem, add_person, list_people, get_person, update_person, connect_people, get_connections, get_suggestions, set_works_at, get_company_for, add_post, get_feed }
import from models.jobs { JobOpening, FitRating, add_job, list_jobs, get_job, rate_fit }
import from models.ai { ask_about_network }

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
