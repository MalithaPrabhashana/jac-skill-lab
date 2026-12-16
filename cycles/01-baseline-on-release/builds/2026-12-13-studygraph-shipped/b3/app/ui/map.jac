import math;
import from "@jac/runtime" { RemoteError }

glob KINDS: dict[LinkKind, str] = {
         LinkKind.PREREQUISITE: "prerequisite of",
         LinkKind.PART: "part of",
         LinkKind.RELATED: "related to",
     },
     LEVELS: dict[Difficulty, str] = {
         Difficulty.EASY: "Easy",
         Difficulty.MEDIUM: "Medium",
         Difficulty.HARD: "Hard",
     };

obj View {
    has x: float = 0.0,
        y: float = 0.0,
        zoom: float = 1.0;
}

def MapTab(course_id: str, version: int, onOpen: Callable[[str], None]) -> JsxElement;

def Hunt(
    reply: SuggestionReply,
    names: dict[str, str],
    onAccept: Callable[[Suggestion], Coroutine[any, any, None]],
    onDismiss: Callable[[Suggestion], None],
    onRetry: Callable[[], Coroutine[any, any, None]],
    onClose: Callable[[], None],
) -> JsxElement;

def ConceptList(concepts: list[ConceptCard], onPick: Callable[[str], None]) -> JsxElement;

def Canvas(data: CourseMap, picked: str, onPick: Callable[[str], None]) -> JsxElement;

def Wire(kind: LinkKind, a: Spot, b: Spot, faint: bool, lit: bool) -> JsxElement;

def Detail(
    course_id: str,
    concept: ConceptCard,
    data: CourseMap,
    onPick: Callable[[str], None],
    onOpen: Callable[[str], None],
) -> JsxElement;
