"""A student's courses: making, listing, renaming and deleting them under the caller's own root."""

import from stdjac { RemoteRejected, remove }

def course_view(c: Course) -> CourseView;

def:prot list_courses -> list[CourseView];

def:prot create_course(name: str) -> CourseView;

def:prot get_course(course_id: str) -> CourseView;

def:prot rename_course(course_id: str, name: str) -> CourseView;

def:prot delete_course(course_id: str) -> bool;
