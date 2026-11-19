import from planner.models { DueItem }
import from planner.api { OpenWork }

def:pub DuePage -> JsxPage {
    has items: list[DueItem] = [];

    can with entry { load(); }

    async def load {
        res = root spawn OpenWork();
        items = sorted(res.reports, key=lambda (d: DueItem) -> str { return d.due + d.title; });
    }

    <div>
        <h1>Due</h1>
        <p>{len(items)} open assignments</p>
        <ul>
            {[<li key={d.course + d.title}>{d.due} {d.title} ({d.course})</li> for d in items]}
        </ul>
    </div>
}
