"""A signed-in student's courses: listing, creating, renaming and deleting them."""

import from stdjac { RemoteRejected, remove }

def:prot list_courses -> list[CourseView];
def:prot get_course(id: str) -> CourseView;
def:prot create_course(name: str) -> CourseView;
def:prot rename_course(id: str, name: str) -> CourseView;
def:prot delete_course(id: str) -> bool;
def clean_name(name: str) -> str;
