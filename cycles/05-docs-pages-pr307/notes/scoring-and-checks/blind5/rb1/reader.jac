"""Reading receipt photos with the model: which photos are taken, what the model is asked, and why it could fail."""

import os;
import re;
import from datetime { date }
import from stdjac { By, ByError, CodecError }

glob MOST_BYTES: int = 2 * 1024 * 1024,
     receipt_reader: dyn By = llm(max_output_retries=2);

obj PhotoRefused(Exception) {}

obj ModelUnusable(Exception) {}

def read_receipt(photo: File) -> Reading by receipt_reader;

sem read_receipt = "Read the photo of a shop receipt: the shop, the date of purchase, and every "
    "thing bought with how many and what the line cost, each with its category. Read only what is "
    "printed; never invent a line.";
sem read_receipt.photo = "The photo of the receipt.";

def photo_kind(head: bytes) -> str;
def take_photo(path: str) -> File;
def has_key -> bool;
def check_key;
def model_trouble(e: Exception) -> str;
def read_photo(path: str) -> Reading;
