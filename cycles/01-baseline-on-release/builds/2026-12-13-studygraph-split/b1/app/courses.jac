import from stdjac { RemoteRejected, caller, remove }

def:prot whoami -> str;

def:prot list_courses -> list[CourseInfo];

def:prot get_course(course_id: str) -> CourseInfo;

def:prot create_course(name: str) -> CourseInfo;

def:prot rename_course(course_id: str, name: str) -> CourseInfo;

def:prot delete_course(course_id: str) -> bool;
