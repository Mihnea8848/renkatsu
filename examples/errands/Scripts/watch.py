# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""What the game tells us while it plays. script.rks puts these functions
into the lists of config.
"""

import store


def arrive(name, abnormal):
    """Counts how often the story comes to each place."""

    if name.startswith("place_"):
        store.visits[name] = store.visits.get(name, 0) + 1


def describe_save(info):
    """Adds the coins to what a save tells of itself."""

    info["coins"] = store.coins
