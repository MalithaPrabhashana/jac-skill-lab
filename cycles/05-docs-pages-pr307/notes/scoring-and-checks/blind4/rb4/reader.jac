"""Reading receipt photos: each photo checked before it is sent, then read by the model into a ReceiptRead."""

import datetime;
import hashlib;
import os;
import re;
import from stdjac { By, ByError, CodecError }

glob MOST_BYTES: int = 2 * 1024 * 1024;

glob READER: dyn By = llm(max_output_retries=2);

obj PhotoRefused(Exception) {}

obj Photo {
    has path: str,
        image: File,
        digest: str;
}

def photo_type(data: bytes) -> str;

def check_photo(path: str) -> Photo;

def read_receipt(photo: File) -> ReceiptRead by READER;

sem read_receipt = "Read the shop receipt in the photo: the shop, the date of the purchase, and "
    "every thing bought with how many, the price of one and the line's amount. Give each thing its "
    "category. Read the numbers exactly as printed.";
sem read_receipt.photo = "A photo of a shop receipt.";

def tidy(read: ReceiptRead) -> ReceiptRead;

def read_photo(photo: Photo) -> ReceiptRead;
