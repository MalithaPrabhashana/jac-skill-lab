import from "@jac/runtime" { Link }

def:pub TagLinks(tags: list[str]) -> JsxElement {
    n: int = len(tags);
    <p>
        {"Tags: "}
        {not tags and "none"}
        {tags and [
            <span key={tags[i]}>
                {i > 0 and ", "}
                <Link to={"/tags/" + tags[i]}>{tags[i]}</Link>
            </span>
            for i in range(n)
        ]}
    </p>
}
