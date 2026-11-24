import from "@jac/runtime" { Link }
import from catalog { TopicSummary, Resource }

def:pub TopicListView(topics: list[TopicSummary]) -> JsxElement {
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

def:pub NameLineView(label: str, names: list[str]) -> JsxElement {
    text = f"{label}: {', '.join(names) if names else 'none'}";
    <p>{text}</p>
}

def:pub TagLinksView(tags: list[str]) -> JsxElement {
    <p>
        {"Tags: "}
        {"none" if not tags else [
            <span key={tag}>
                {", " if i > 0 else ""}
                <Link to={"/tags/" + encodeURIComponent(tag)}>{tag}</Link>
            </span>
            for (i, tag) in enumerate(tags)
        ]}
    </p>
}

def:pub ResourceListView(resources: list[Resource]) -> JsxElement {
    <ul>
        {[
            <li key={i}>
                <a href={r.url} target="_blank" rel="noreferrer">{r.title}</a>
            </li>
            for (i, r) in enumerate(resources)
        ]}
    </ul>
}
