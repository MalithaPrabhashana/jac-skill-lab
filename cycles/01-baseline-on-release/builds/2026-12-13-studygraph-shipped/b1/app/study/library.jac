import from stdjac { RemoteRejected }

def my_courses -> list[Course];

def my_course(id: str) -> Course;

def note_in(course: Course, id: str) -> Note;

def required(text: str, what: str, most: int) -> str;
