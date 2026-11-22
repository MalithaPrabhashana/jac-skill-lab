import from "@jac/runtime" { Link }
import from catalog { TopicSummary }

def:pub TopicList(topics: list[TopicSummary]) -> JsxElement {
    <ul>
        {[
            <li key={t.id}>
                <Link to={"/topics/" + t.id}>{t.name}</Link>
                {t.learned and <span> (learned)</span>}
            </li>
            for t in topics
        ]}
    </ul>
}
