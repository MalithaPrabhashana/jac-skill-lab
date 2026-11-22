"""Shared, presentation-only pieces reused across pages."""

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

def:pub TagLinksView(tags: list[str]) -> JsxElement {
    <p>
        {"Tags: "}
        {"none" if len(tags) == 0 else [
            <span key={tags[i]}>
                {", " if i > 0 else ""}
                <Link to={"/tags/" + tags[i]}>{tags[i]}</Link>
            </span>
            for i in range(len(tags))
        ]}
    </p>
}

def:pub NameLineView(label: str, names: list[str]) -> JsxElement {
    <p>{label + ": " + (", ".join(names) if len(names) > 0 else "none")}</p>
}

def:pub ResourceListView(resources: list[Resource]) -> JsxElement {
    <ul>
        {[
            <li key={str(i)}>
                <a href={resources[i].url} target="_blank">{resources[i].title}</a>
            </li>
            for i in range(len(resources))
        ]}
    </ul>
}
