import asyncio;
import from js { JsNull }
import from "@jac/runtime" { Link, RemoteError }
import from "react-markdown" { default as Markdown }

def linked_citations(view: ExchangeView) -> str;

def:pub AnswerLink(href: str = "", children: any = None, **rest: any) -> JsxElement;

def:pub TutorTab(course_id: str) -> JsxElement;

def:pub ExchangeRow(
    view: ExchangeView,
    live: str | None,
    problem: str,
    busy: bool,
    onRetry: Callable[[], any],
    onOpen: Callable[[Citation], None],
) -> JsxElement;
