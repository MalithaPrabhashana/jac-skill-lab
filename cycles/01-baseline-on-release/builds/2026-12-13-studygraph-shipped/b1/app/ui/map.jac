import from js { JsNull }
import from "@jac/runtime" { Link, RemoteError }
import from "d3-selection" { select }
import from "d3-zoom" { zoom, zoomIdentity }

glob PHRASES: dict[str, tuple[str, str]] = {
    "PREREQUISITE_OF": ("Needed for", "Needs"),
    "PART_OF": ("Part of", "Includes"),
    "RELATED_TO": ("Related to", "Related to"),
};

def:pub MapTab(course_id: str) -> JsxElement;

def:pub ConceptGraph(map: ConceptMap, chosen: str, onChoose: Callable[[str], None]) -> JsxElement;

def:pub Edge(a: Spot, b: Spot, kind: Relation, lit: bool) -> JsxElement;

def name_in(map: ConceptMap, id: str) -> str;

def:pub ConceptPanel(
    course_id: str, map: ConceptMap, concept: ConceptCard, onChoose: Callable[[str], None]
) -> JsxElement;

def:pub Suggestions(
    course_id: str,
    map: ConceptMap,
    onAdded: Callable[[], Coroutine[any, any, None]],
    onClose: Callable[[], any],
) -> JsxElement;
