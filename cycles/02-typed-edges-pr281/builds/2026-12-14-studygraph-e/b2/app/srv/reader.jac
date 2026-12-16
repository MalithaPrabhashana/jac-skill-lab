"""Turns an uploaded note's bytes into plain text: decoding text files and pulling the text layer out of PDFs."""

import importlib;
import from pypdf { PdfReader }

def text_of_bytes(data: bytes) -> str;

def pdf_text(data: bytes) -> str;
