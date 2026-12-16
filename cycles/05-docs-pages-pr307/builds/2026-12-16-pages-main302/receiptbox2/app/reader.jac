"""Reading a receipt photo with the model: which photos may be sent, the reading itself, and why the model failed."""

import datetime;
import os;
import re;
import from stdjac { By, ByError, CodecError }

glob MOST_BYTES: int = 2 * 1024 * 1024;

glob reader: dyn By = llm(max_output_retries=2);

obj PhotoRefused(Exception) {}

obj ModelFailed(Exception) {}

def photo_kind(head: bytes) -> str;

def check_photo(path: str) -> File;

def read_receipt(photo: File) -> ReadReceipt by reader;

sem read_receipt = "Read the photo of a shop receipt: the shop, the date and every thing bought, "
    "with how many and the price of one, and choose each thing's category.";
sem read_receipt.photo = "The photo of the receipt.";

def checked(read: ReadReceipt) -> ReadReceipt;

def has_key -> bool;

def local_server -> str;

def model_ready;

def explain(e: Exception) -> str;

def read_photo(photo: File) -> ReadReceipt;
