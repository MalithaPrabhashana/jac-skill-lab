import from "@jac/runtime" { Link }
import from server.network { Person, list_people, my_person, ensure_my_person }

def:pub HomePage -> JsxPage {
    has people: list[Person] = [],
        me: Person | None = None,
        loading: bool = True,
        name: str = "",
        headline: str = "",
        company: str = "",
        skillsText: str = "";

    can with entry { load(); }

    async def load {
        loading = True;
        me = await my_person();
        people = await list_people();
        loading = False;
    }

    async def createProfile(e: FormEvent) {
        e.preventDefault();
        if name.strip() == "" {
            return;
        }
        skills: list[str] = [s.strip() for s in skillsText.split(",") if s.strip() != ""];
        me = await ensure_my_person(name.strip(), headline.strip(), company.strip(), skills);
        await load();
    }

    <div>
        {loading and <p>Loading...</p>}
        {(not loading and me is None) and <div style={{"maxWidth": "480px", "border": "1px solid #ddd", "borderRadius": "12px", "padding": "24px"}}>
            <h2 style={{"marginTop": "0"}}>Create your profile</h2>
            <form onSubmit={createProfile}>
                <input placeholder="Full name" value={name}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "8px"}}
                    onChange={lambda (e: ChangeEvent) { name = e.target.value; }}/>
                <input placeholder="Headline (e.g. Backend Engineer)" value={headline}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "8px"}}
                    onChange={lambda (e: ChangeEvent) { headline = e.target.value; }}/>
                <input placeholder="Where do you work?" value={company}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "8px"}}
                    onChange={lambda (e: ChangeEvent) { company = e.target.value; }}/>
                <input placeholder="Skills, comma separated" value={skillsText}
                    style={{"width": "100%", "padding": "8px", "marginBottom": "12px"}}
                    onChange={lambda (e: ChangeEvent) { skillsText = e.target.value; }}/>
                <button type="submit" style={{"padding": "8px 16px"}}>Create profile</button>
            </form>
        </div>}
        {(not loading and me is not None) and <div>
            <div style={{"marginBottom": "20px"}}>
                <Link to={"/people/" + jid(me)} style={{"fontWeight": "bold"}}>My profile: {me.name}</Link>
            </div>
            <h2>People on ProNet</h2>
            <div style={{"display": "grid", "gap": "12px"}}>
                {[
                    <Link key={jid(p)} to={"/people/" + jid(p)}
                        style={{"display": "block", "border": "1px solid #ddd", "borderRadius": "10px", "padding": "14px", "textDecoration": "none", "color": "inherit"}}>
                        <div style={{"fontWeight": "bold"}}>{p.name}{" (you)" if jid(p) == jid(me) else ""}</div>
                        <div style={{"color": "#555"}}>{p.headline}</div>
                        <div style={{"color": "#888", "fontSize": "0.9em"}}>{p.company}</div>
                    </Link>
                    for p in people
                ]}
            </div>
        </div>}
    </div>
}
