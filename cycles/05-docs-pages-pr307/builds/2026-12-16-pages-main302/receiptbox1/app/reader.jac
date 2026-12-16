"""Reading receipt photos with the model: which photos may be sent, and why, in one line, the model could not be used."""

import os;
import from stdjac { By, ByError, CodecError }

obj PhotoProblem(Exception) {}

obj ModelProblem(Exception) {}

glob MOST_BYTES: int = 2 * 1024 * 1024,
     READER: dyn By = llm(max_output_retries=2);

def read_receipt(scan: File) -> ReadReceipt by READER;

sem read_receipt = "Read a photo of a shop receipt: the shop, the date, and every line of things "
    "bought.";
sem read_receipt.scan = "The photo of the receipt.";

def photo_type(head: bytes) -> str;

def photo_file(path: str) -> File;

def why(text: str, misfit: bool = False) -> str;

def read_photo(scan: File) -> ReadReceipt;
