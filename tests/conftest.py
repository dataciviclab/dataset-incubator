"""Fixture condivise per i test di dataset-incubator.

Aggiunge la root del repo a ``sys.path``: i test dei candidate importano i
``preprocess.py`` per path, ma la root serve anche a ``templates/``.
"""

from __future__ import annotations

import sys
from pathlib import Path

_REPO_ROOT = Path(__file__).resolve().parents[1]

if str(_REPO_ROOT) not in sys.path:
    sys.path.insert(0, str(_REPO_ROOT))
