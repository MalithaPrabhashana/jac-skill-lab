import from "@jac/runtime" { Link }

def:pub TagLinks(tags: list[str]) -> JsxElement {
    <p>
        {"Tags: "}
        {"none" if not tags else [
            <span key={tags[i]}>
                {", " if i > 0 else ""}
                <Link to={"/tags/" + tags[i]}>{tags[i]}</Link>
            </span>
            for i in range(len(tags))
        ]}
    </p>
}
