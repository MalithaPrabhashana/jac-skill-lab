import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { PersonView, get_person, suggestions, remove_person }
import from feed { PostView, feed }
import from components.personList { PersonList }
import from components.connectForm { ConnectForm }
import from components.jobAssignForm { JobAssignForm }
import from components.postForm { PostForm }
import from components.feedList { FeedList }

def:pub PersonPage -> JsxPage {
    params = useParams();
    personId: str = params["id"];
    nav = useNavigate();

    has view: PersonView | None = None,
        suggested: list[str] = [],
        posts: list[PostView] = [];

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

    skillsText = ", ".join(view.skills) if view and len(view.skills) > 0 else "none";
    jobText = (view.title + " at " + view.company) if view and view.company else "none";
    suggestedText = ", ".join(suggested) if len(suggested) > 0 else "none";

    <div>
        <Link to="/people">All people</Link>
        <h1>{view.name if view else ""}</h1>
        <p>{view.headline if view else ""}</p>
        <p>{"Skills: " + skillsText}</p>
        <p>{"Works at: " + jobText}</p>
        <h2>Connections</h2>
        <PersonList people={view.connections if view else []}/>
        <p>{"Suggested: " + suggestedText}</p>
        <ConnectForm personId={personId} onConnected={lambda { load(); }}/>
        <JobAssignForm personId={personId} onSaved={lambda { load(); }}/>
        <PostForm personId={personId}/>
        <h2>Feed</h2>
        <FeedList posts={posts}/>
        <button onClick={lambda { remove(); }}>Remove person</button>
    </div>
}
