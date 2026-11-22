import from catalog { Resource }

def:pub ResourceList(resources: list[Resource]) -> JsxElement {
    <ul>
        {[
            <li key={i}>
                <a href={resources[i].url} target="_blank" rel="noreferrer">{resources[i].title}</a>
            </li>
            for i in range(len(resources))
        ]}
    </ul>
}
