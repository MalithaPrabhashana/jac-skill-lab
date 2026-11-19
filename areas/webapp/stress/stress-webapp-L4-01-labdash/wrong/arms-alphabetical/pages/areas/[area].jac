import from "@jac/runtime" { useParams }
import from lab { SkillInfo, list_skills }

def:pub AreaPage -> JsxPage {
    has skills: list[SkillInfo] = [];

    params = useParams();
    area: str = params["area"];

    async can with entry {
        skills = await list_skills(area);
    }

    <div>
        <h1>{area}</h1>
        {[
            <details key={s.version + s.name}>
                <summary>
                    {s.version + "/" + s.name}{" · "}{str(s.words) + " words"}
                    {(" · same text as " + s.same_as) if s.same_as else ""}
                </summary>
                <pre>{s.text}</pre>
            </details>
            for s in skills
        ]}
    </div>
}
