"""The garden and the answers to its questions as plain text, for the command line and the assistant alike."""

import from datetime { date }

def planting_line(pl: Planting) -> str;

def show_beds -> str;

def show_plants -> str;

def show_pairs(plant_name: str = "") -> str;

def show_plantings(bed_name: str = "") -> str;

def show_water(on: date) -> str;

def show_harvest(on: date) -> str;

def show_advice(bed_name: str) -> str;

def show_affected(name: str, bed_name: str = "") -> str;
