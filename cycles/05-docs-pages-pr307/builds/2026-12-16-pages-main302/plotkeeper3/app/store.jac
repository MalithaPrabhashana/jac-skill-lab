"""Keeps the garden between runs in plotkeeper.json, in the folder Plotkeeper is run in."""

import json;
import os;

glob FILE_NAME: str = "plotkeeper.json";

def garden_file -> str;

def load(path: str);

def save(path: str);
