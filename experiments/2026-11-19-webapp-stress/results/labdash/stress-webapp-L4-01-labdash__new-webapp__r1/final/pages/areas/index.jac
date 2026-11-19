import from "@jac/runtime" { Link }
import from ...lab { list_areas }

def:pub AreasPage -> JsxPage {
    has areas: list[str] = [];

    can with entry { load(); }

    async def load {
        areas = await list_areas();
    }

    <div>
        <h1>Areas</h1>
        <ul>
            {[
                <li key={a}>
                    <Link to={f"/areas/{a}"}>{a}</Link>
                </li>
                for a in areas
            ]}
        </ul>
    </div>
}
