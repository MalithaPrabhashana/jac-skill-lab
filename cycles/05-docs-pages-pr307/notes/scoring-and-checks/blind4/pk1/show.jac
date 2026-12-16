"""The garden as text: the lines the commands print and the assistant's actions return."""

import from datetime { date }

def show_beds -> str;

def show_plants -> str;

def show_pairs -> str;

def describe(there: Planting) -> str;

def show_water -> str;

def show_harvest -> str;

def show_fits(bed_name: str) -> str;

def show_affected(plant_name: str, bed_name: str) -> str;
