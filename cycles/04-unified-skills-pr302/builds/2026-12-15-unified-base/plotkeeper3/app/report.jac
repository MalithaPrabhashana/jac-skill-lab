"""Plain-text views of the garden, the same for the plain commands and for the assistant's tools."""
import from datetime { date }

def plural(n: int, word: str) -> str;

def days_text(n: int) -> str;

def planting_line(p: Planting) -> str;

def show_beds -> str;

def show_bed(name: str) -> str;

def show_plants -> str;

def show_pairs(about: str = "") -> str;

def show_water(today: date) -> str;

def show_harvest(today: date) -> str;

def show_fit(bed_name: str) -> str;

def show_affected(plant_name: str, bed_name: str = "") -> str;
