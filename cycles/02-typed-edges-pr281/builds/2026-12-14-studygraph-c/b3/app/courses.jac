"""The courses a signed-in student keeps: list, create, rename and delete them."""

import from stdjac { RemoteRejected }

def:prot list_courses -> list[CourseInfo];

def:prot create_course(name: str) -> CourseInfo;

def:prot rename_course(course_id: str, name: str) -> CourseInfo;

def:prot delete_course(course_id: str) -> bool;
