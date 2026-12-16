impl UsesTable(
    uses: list[UseLine], onRemove: Callable[[UseLine], Coroutine[any, any, None]]
) -> JsxElement {
    if len(uses) == 0 {
        return <Empty>It uses nothing yet. Add an ingredient or another recipe below.</Empty>;
    }
    return <table className="t">
        <thead>
            <tr>
                <th>Uses</th>
                <th className="n">Quantity</th>
                <th className="n">Cost</th>
                <th>Allergens</th>
                <th />
            </tr>
        </thead>
        <tbody>
            {[
                <tr key={u.kind + u.id}>
                    <td>
                        {<Link to={f"/recipe/{u.id}"}>{u.name}</Link>
                            if u.kind == "recipe"
                            else <span>{u.name}</span>}
                        {<span className="tag recipe" style={{"marginLeft": "6px"}}>recipe</span>
                            if u.kind == "recipe"
                            else None}
                    </td>
                    <td className="n">{qty(u.quantity)} {u.unit
                            + ("s" if u.unit == "piece" and u.quantity != 1.0 else "")}</td>
                    <td className="n">{money(u.cost)}</td>
                    <td>
                        <div className="chips">
                            {[<span key={a} className="tag">{a}</span> for a in u.allergens]}
                        </div>
                    </td>
                    <td className="n">
                        <button
                            className="x"
                            title={f"Stop using {u.name}"}
                            aria-label={f"Stop using {u.name}"}
                            onClick={lambda { onRemove(u) }}
                        >×</button>
                    </td>
                </tr>
                for u in uses
            ]}
        </tbody>
    </table>;
}

impl source_text(s: AllergenSource) -> str {
    if len(s.path) == 0 {
        return f"{s.ingredient}, used directly";
    }
    return " → ".join(s.path[1:] + [s.ingredient]);
}

impl AllergenPanel(allergens: list[AllergenInfo]) -> JsxElement {
    if len(allergens) == 0 {
        return <p
            className="muted"
        >None of gluten, dairy, egg, nuts, soy or fish, however deep it goes.</p>;
    }
    return <ul className="list">
        {[
            <li key={a.allergen} className="item">
                <span className="tag">{a.allergen}</span>
                <div className="grow">
                    {[
                        <div key={str(i)} className="path">
                            {<span>brought in by <Link to={f"/recipe/{s.via_id}"}>
                                    {s.via}
                                </Link>: </span>
                                if s.via != ""
                                else None}
                            {source_text(s)}
                        </div>
                        for (i, s) in enumerate(a.sources)
                    ]}
                </div>
            </li>
            for a in allergens
        ]}
    </ul>;
}

impl UsedInPanel(users: list[UsedIn]) -> JsxElement {
    if len(users) == 0 {
        return <p className="muted">No other recipe uses this one.</p>;
    }
    return <ul className="list">
        {[
            <li key={u.id} className="item">
                <div className="grow">
                    <Link to={f"/recipe/{u.id}"} className="title">{u.name}</Link>
                    <div className="path">
                        {"uses it directly" if u.depth == 1 else "through " + " → ".join(u.path)}
                    </div>
                </div>
            </li>
            for u in users
        ]}
    </ul>;
}
