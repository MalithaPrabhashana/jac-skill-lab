import from ...planner.models { DueItem }
import from ...planner.api { OpenWork }

def:pub DuePage -> JsxPage {
    has items: list[DueItem] = [];

    can with entry { load(); }

    async def load {
        res = root spawn OpenWork();
        items = res.reports;
    }

    <div>
        <p>{len(items)} open assignments</p>
        <ul>
            {[
                <li key={it.course + it.title + it.due}>
                    {it.due} {it.title} ({it.course})
                </li>
                for it in items
            ]}
        </ul>
    </div>
}
