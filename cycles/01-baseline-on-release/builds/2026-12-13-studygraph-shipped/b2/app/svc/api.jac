import time;
import from stdjac { RemoteRejected, remove }

def course_view(c: Course, offset: int = 0) -> CourseView;

def note_view(n: Note) -> NoteView;

def:prot list_courses(offset: int) -> list[CourseView];

def:prot create_course(name: str) -> CourseView;

def:prot rename_course(course: str, name: str) -> CourseView;

def:prot delete_course(course: str);

def:prot list_notes(course: str) -> list[NoteView];

def:prot read_note(course: str, note: str) -> NoteDetail;

@accepts(
    most=25000000,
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
def:prot add_file_note(course: str, title: str, file: File) -> NoteView;

def:prot add_text_note(course: str, title: str, text: str) -> NoteView;

def:prot retry_note(course: str, note: str) -> NoteView;

def:prot delete_note(course: str, note: str);
