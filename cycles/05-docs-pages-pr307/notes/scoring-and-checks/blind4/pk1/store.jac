"""Keeps the garden between runs: reads it from and writes it to plotkeeper.json in the current folder."""

import json;
import os;

glob GARDEN_FILE: str = "plotkeeper.json";

obj BadFile(Exception) {}

def to_data -> dict[str, any];

def from_data(data: any);

def load(path: str);

def save(path: str);
