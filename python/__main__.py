"""Allow ``python -m python`` as a shortcut for ``python -m python.cli``."""

import sys

from .cli import main

if __name__ == "__main__":
    sys.exit(main())
