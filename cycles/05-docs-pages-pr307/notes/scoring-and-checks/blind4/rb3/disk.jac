"""The file in the current folder that keeps the receipts between runs: read into the graph, and written back."""

import json;
import os;

glob DATA_FILE: str = "receiptbox.json";

def data_path -> str;

def load(path: str);

def receipt_record(r: Receipt) -> dict[str, any];

def save(path: str);
