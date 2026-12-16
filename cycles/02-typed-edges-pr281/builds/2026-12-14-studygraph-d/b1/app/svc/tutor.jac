"""The tutor chat: answers streamed from the student's own notes, with cited sources and kept history.

Each question retrieves the note passages that best match it (and the previous question, for
follow-ups), and the model is told to answer only from them and to say when the notes do not
cover a question. Citations are the `[Note: title]` marks in the answer that name a real note."""

import re;
import from stdjac { ByError, ByEventKind, Message, RemoteRejected, commit, latest_turns, remove }

glob STOP: set[str] = set(
    "the a an and or of to in on for is are was were be been it this that what which who how why "
    "when where do does did can could should would with from by as at about into than then there "
    "their them they you your my me i we our explain tell describe define between "
    "difference".split(),
);

def:prot chat_history(course_id: str) -> list[ChatEntryView];
def:prot ask_tutor(course_id: str, question: str) -> Iterator[ChatPiece];
def:prot clear_chat(course_id: str) -> bool;
def chat_of(course: Course) -> Chat;
def entries_of(course: Course) -> list[ChatEntry];
def entry_view(e: ChatEntry) -> ChatEntryView;
def terms_of(text: str) -> list[str];
def passages(course: Course) -> list[Excerpt];
def retrieve(course: Course, query: str) -> list[Excerpt];
def relevant_concepts(course: Course, query: str) -> list[ConceptBrief];
def cited_titles(answer: str, titles: list[str]) -> list[str];
