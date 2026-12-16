"""Keeps the garden between runs: plotkeeper.json in the current folder, read into the graph and written back."""

import json;
import os;

def garden_file -> str;

def garden_to_dict -> dict[str, any];

def garden_from_dict(data: dict[str, any]);

def load_garden(path: str);

def save_garden(path: str);
