"""A student's courses: listing, creating, renaming and deleting them."""

import from stdjac { RemoteRejected }

def:prot list_courses -> list[CourseInfo];

def:prot get_course(id: str) -> CourseInfo;

def:prot create_course(name: str) -> CourseInfo;

def:prot rename_course(id: str, name: str) -> CourseInfo;

def:prot delete_course(id: str) -> bool;
