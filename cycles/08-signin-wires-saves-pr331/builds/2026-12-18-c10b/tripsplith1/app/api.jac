"""The functions the pages call. Each one is for a signed-in caller only, and acts as that caller."""

import from stdjac { caller }

def:prot whoami -> str {
    return caller();
}
