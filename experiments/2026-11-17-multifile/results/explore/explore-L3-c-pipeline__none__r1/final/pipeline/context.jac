"""Shared state passed between pipeline stages."""

obj Context {
    has text: str = "";
    has tokens: list[str] = [];
    has results: dict[str, int] = {};
}
