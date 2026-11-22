# "Label: a, b, c", or "Label: none" for an empty list.
def:pub NameLine(label: str, names: list[str]) -> JsxElement {
    text: str = label + ": " + (", ".join(names) if names else "none");
    <p>{text}</p>
}
