import from "@jac/runtime" { Link, useParams }
import from ...lab { SkillInfo, list_skills }

def:pub AreaPage -> JsxPage {
    has skills: list[SkillInfo] = [],
        loaded: bool = False,
        shown: list[str] = [];

    params = useParams();
    area = params["area"];

    can with entry { load(); }

    async def load {
        skills = await list_skills(area);
        loaded = True;
    }

    def toggle(key: str) {
        if key in shown {
            shown = [k for k in shown if k != key];
        } else {
            shown = shown + [key];
        }
    }

    <div>
        <h1>{area}</h1>
        {loaded and len(skills) == 0 and <p>No skills.</p>}
        <ul>
            {[
                <li key={f"{s.version}/{s.name}"}>
                    <p>
                        {f"{s.version}/{s.name}"} — {s.words} words
                        {s.same_as and f" — same text as {s.same_as}"}
                    </p>
                    <button onClick={lambda { toggle(f"{s.version}/{s.name}"); }}>
                        {"Hide text" if f"{s.version}/{s.name}" in shown else "Show text"}
                    </button>
                    {(f"{s.version}/{s.name}" in shown) and <pre>{s.text}</pre>}
                </li>
                for s in skills
            ]}
        </ul>
    </div>
}
