import time;
import from stdjac { remove }

def card(course: Course) -> CourseCard;

def:prot list_courses -> list[CourseCard];

def:prot open_course(course_id: str) -> CourseCard;

def:prot create_course(name: str) -> CourseCard;

def:prot rename_course(course_id: str, name: str) -> CourseCard;

def:prot delete_course(course_id: str);
