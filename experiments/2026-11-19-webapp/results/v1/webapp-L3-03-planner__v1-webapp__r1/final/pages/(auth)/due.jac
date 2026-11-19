import from planner.api { OpenWork }
import from planner.models { DueItem }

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
                <li key={i.course + "|" + i.title + "|" + i.due}>
                    {i.due} {i.title} ({i.course})
                </li>
                for i in items
            ]}
        </ul>
    </div>
}
