"""Declarations for family-tree queries; bodies live in tree.impl.jac."""

import from .people { Person, ParentOf }

walker Ancestors {
    has found: list[str] = [];

    can collect with Person entry;
}

def add_parent(child: Person, parent: Person) -> None;

def ancestors(p: Person) -> list[str];

def siblings(p: Person) -> list[str];

def generations(p: Person) -> int;
