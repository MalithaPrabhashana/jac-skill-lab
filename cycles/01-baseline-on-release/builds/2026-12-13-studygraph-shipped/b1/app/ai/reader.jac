import io;
import from pypdf { PdfReader }

obj Transcript {
    has text: str,
        readable: bool;
}

sem Transcript.text = "Everything written on the pages, in reading order, as plain text. Keep "
    "headings, lists and formulas, with formulas in plain Unicode. Describe a diagram in square "
    "brackets: what it shows, its labels and its arrows.";
sem Transcript.readable = "False when the pages hold no study notes that can be read.";

obj UnreadableNote(Exception) {}

def transcribe(scan: File) -> Transcript by llm(max_tokens=16000);

sem transcribe = "Copy out a student's lecture notes from a photo or a scan, which may be "
    "handwritten or on a whiteboard. Copy what is there: correct no facts and add nothing.";
sem transcribe.scan = "The photo or the scanned pages.";

def pdf_text(data: bytes) -> str;

def read_note_file(file: File) -> str;

def read_scan(file: File) -> str;
