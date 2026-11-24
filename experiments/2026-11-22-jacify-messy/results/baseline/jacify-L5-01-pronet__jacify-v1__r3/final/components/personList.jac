import from "@jac/runtime" { Link }
import from store { PersonSummary }

def PersonList(people: list[PersonSummary]) -> JsxElement {
    <ul>
        {[
            <li key={p.id}>
                <Link to={"/people/" + p.id}>{p.name}</Link>
            </li>
            for p in people
        ]}
    </ul>
}
