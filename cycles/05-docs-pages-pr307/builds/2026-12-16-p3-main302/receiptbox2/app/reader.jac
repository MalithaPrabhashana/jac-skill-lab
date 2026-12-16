"""Reading a receipt's photo: the checks made before anything is sent, and the model's reading of what it shows."""

import hashlib;
import os;

glob MOST_BYTES: int = 2 * 1024 * 1024;

obj PhotoError(Exception) {}

obj Photo {
    has path: str,
        image: File,
        digest: str;
}

def photo_kind(head: bytes) -> str;

def load_photo(path: str) -> Photo;

def read_receipt(photo: File) -> Draft by answerer();

sem read_receipt = "Read the shop receipt in the photo: the shop, the date and every line of "
    "things bought. Give each thing a category.";
sem read_receipt.photo = "A photo of a shop receipt.";
