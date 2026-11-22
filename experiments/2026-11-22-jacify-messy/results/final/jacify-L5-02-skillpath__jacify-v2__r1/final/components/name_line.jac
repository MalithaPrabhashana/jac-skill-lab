def:pub NameLine(label: str, names: list[str]) -> JsxElement {
    joined: str = ", ".join(names) if len(names) > 0 else "none";
    <p>{label + ": " + joined}</p>
}
