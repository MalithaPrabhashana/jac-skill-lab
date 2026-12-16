import from stdjac { RemoteRejected, ByError, commit, remove }

glob MAX_TEXT: int = 400000;

def kind_of(ctype: str) -> str;
def read_text(n: Note) -> str;
def fail_note(n: Note, message: str) -> Progress;

@accepts(
    most=20000000,
    kinds=[
        "application/pdf",
        "text/plain",
        "text/markdown",
        "image/png",
        "image/jpeg",
        "image/webp",
        "image/gif",
    ],
)
def:prot add_note(course_id: str, title: str, upload: File) -> NoteInfo;

def:prot add_text_note(course_id: str, title: str, text: str) -> NoteInfo;
def:prot list_notes(course_id: str) -> list[NoteInfo];
def:prot get_note(note_id: str) -> NoteText;
def:prot delete_note(note_id: str) -> bool;
def:prot process_note(note_id: str) -> Iterator[Progress];
def merge_found(c: Course, n: Note, found: list[ExtractedConcept]) -> list[Concept];
def link_found(c: Course, mine: list[Concept], text: str) -> int;
