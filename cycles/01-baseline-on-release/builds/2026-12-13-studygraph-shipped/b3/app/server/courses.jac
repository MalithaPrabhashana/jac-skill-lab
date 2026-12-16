import time;
import from stdjac { RemoteRejected }

def card_of(course: Course) -> CourseCard;

def course_name(typed: str) -> str;

def:prot overview(offset: int) -> Overview;

def:prot add_course(name: str) -> CourseCard;

def:prot rename_course(course_id: str, name: str) -> CourseCard;

def:prot delete_course(course_id: str);
