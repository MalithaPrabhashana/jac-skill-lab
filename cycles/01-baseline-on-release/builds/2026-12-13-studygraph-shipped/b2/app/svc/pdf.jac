import importlib;
import from pypdf { PdfReader, PdfWriter }
import from stdjac { RemoteRejected }

obj PdfProblem(Exception) {}

def pdf_text(data: bytes, on_page: Callable[[int, int], None]) -> str;

def pdf_parts(data: bytes, size: int) -> list[bytes];
