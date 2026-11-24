import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonView, get_person, remove_person, suggestions }
import from feed { PostView, feed }
import from components.person_list { PersonList }
import from components.connect_form { ConnectForm }
import from components.job_assign_form { JobAssignForm }
import from components.post_form { PostForm }
import from components.feed_list { FeedList }

def:pub PersonPage -> JsxPage {
    has view: PersonView | None = None,
        suggested: list[str] = [],
        posts: list[PostView] = [];

    params = useParams();
    personId: str = params["id"];
    nav = useNavigate();

    can with [personId] entry { load(); }

    async def load {
        view = await get_person(personId);
        suggested = await suggestions(personId);
        posts = await feed(personId);
    }

    async def remove {
        await remove_person(personId);
        nav("/people");
    }

    name = view.name if view else "";
    headline = view.headline if view else "";
    skillsText = ", ".join(view.skills) if view and view.skills else "none";
    jobText = (view.title + " at " + view.company) if view and view.company else "none";
    connections = view.connections if view else [];
    suggestedText = ", ".join(suggested) if suggested else "none";

    <div>
        <Link to="/people">All people</Link>
        <h1>{name}</h1>
        <p>{headline}</p>
        <p>{"Skills: " + skillsText}</p>
        <p>{"Works at: " + jobText}</p>
        <h2>Connections</h2>
        <PersonList people={connections}/>
        <p>{"Suggested: " + suggestedText}</p>
        <ConnectForm personId={personId} onConnected={lambda { load(); }}/>
        <JobAssignForm personId={personId} onSaved={lambda { load(); }}/>
        <PostForm personId={personId} onPosted={lambda { load(); }}/>
        <h2>Feed</h2>
        <FeedList posts={posts}/>
        <button onClick={lambda { remove(); }}>Remove person</button>
    </div>
}
