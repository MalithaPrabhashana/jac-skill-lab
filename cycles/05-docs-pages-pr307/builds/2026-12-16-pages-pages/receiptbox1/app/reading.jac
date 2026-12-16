"""Reading receipt photos: each photo checked before anything is sent, then the model asked for its shop, date and lines."""

import os;
import from stdjac { By, ByError, CodecError }

glob MOST_BYTES: int = 2 * 1024 * 1024;

glob standin: dyn By | None = None;

obj Reading {
    has is_receipt: bool,
        receipt: ReceiptIn;
}

sem Reading = "What a photo shows.";
sem Reading.is_receipt = "Whether the photo is of a shop receipt that can be read.";
sem Reading.receipt = "What the receipt says. When the photo is no receipt: an empty shop, date "
    "and lines.";

obj BadPhoto(Exception) {}

def photo_kind(head: bytes) -> str;
def open_photo(path: str) -> File;
def use_reader(answerer: dyn By | None);
def reader -> dyn By;
def read_photo(scan: File) -> Reading by reader();
def read_receipt(scan: File, path: str) -> ReceiptIn;

sem read_photo = "Read a photo of a shop receipt: the shop, the date and every line, as printed. "
    "Give each thing bought the category it belongs to. Prices are plain numbers in the receipt's "
    "currency.";
sem read_photo.scan = "The photo.";
