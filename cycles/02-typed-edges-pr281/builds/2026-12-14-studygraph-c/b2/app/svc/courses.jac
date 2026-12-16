"""A student's courses: listing, creating, renaming and deleting them, each under the caller's own root."""

import from stdjac { RemoteRejected, remove }

def:prot list_courses -> list[CourseInfo];

def:prot create_course(name: str) -> CourseInfo;

def:prot rename_course(course_id: str, name: str) -> CourseInfo;

def:prot delete_course(course_id: str) -> bool;

def clean_name(name: str) -> str;
