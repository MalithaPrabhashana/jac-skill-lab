"""A signed-in student's courses: listing, making, renaming and deleting them with everything they hold."""

import from stdjac { RemoteRejected, remove }

def:prot list_courses -> list[CourseInfo];

def:prot add_course(name: str) -> CourseInfo;

def:prot rename_course(course_id: str, name: str) -> CourseInfo;

def:prot delete_course(course_id: str) -> bool;

def:prot get_course(course_id: str) -> CourseInfo;
