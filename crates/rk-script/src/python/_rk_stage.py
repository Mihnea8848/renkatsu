# Copyright (c) 2026 Mihnea Gîrbăcică (Mihnea8848)
# SPDX-License-Identifier: LicenseRef-PolyForm-Shield-1.0.0

"""The stage: what the story has set on the 3D scene.

It lives in the story's store as `_stage`, made of revertable objects, so
rollback and saves keep it as they keep any store variable. Its values are
immutable (strings, numbers, tuples) or revertable objects, so every change
is recorded. The host gets it whole after a rollback or a load (snapshot),
and shows it at once: blends and moves are not replayed.
"""

import json

from _rk_revertable import RevertableObject, RevertableList, RevertableDict

CLOTHING = ("on", "half", "off")


class OnStage(RevertableObject):
    """A character on stage, by its image tag."""

    def __init__(self, tag):
        self.tag = tag
        # Image attributes, as `show sumire happy` gives them.
        self.attributes = ()
        # Clothing slot to "on", "half" or "off".
        self.clothes = RevertableDict()
        self.pose = None
        # (clip, looping) played outside the Timeline, or None.
        self.animation = None
        # Raw face values by name.
        self.face = RevertableDict()
        # What the eyes and neck follow, such as "camera".
        self.look = None

    def snapshot(self):
        return {
            "tag": self.tag,
            "attributes": list(self.attributes),
            "clothes": dict(self.clothes),
            "pose": self.pose,
            "animation": None if self.animation is None else { "name": self.animation[0], "looping": self.animation[1] },
            "face": { k : float(v) for k, v in self.face.items() },
            "look": self.look,
        }


class Stage(RevertableObject):

    def __init__(self):
        # The .rkscene shown, by name.
        self.scene = None
        # Characters on stage, in the order they were shown.
        self.characters = RevertableList()
        # The camera the story cut or moved to.
        self.shot = None
        # Light name to (on, ((value name, value), ...)).
        self.lights = RevertableDict()
        # Door name to how open it is, 0 to 1.
        self.doors = RevertableDict()
        # Prop name to (shown, where or None).
        self.props = RevertableDict()
        self.map_time = None
        # (section, looping, playing) of the Timeline, or None.
        self.timeline = None

    def character(self, tag, create=True):
        """The character `tag` on stage; with `create`, put on stage if it
        is not."""

        for c in self.characters:
            if c.tag == tag:
                return c

        if not create:
            return None

        c = OnStage(tag)
        self.characters.append(c)
        return c

    def snapshot(self):
        return {
            "scene": self.scene,
            "characters": [ c.snapshot() for c in self.characters ],
            "shot": self.shot,
            "lights": { k : { "on": on, "values": { n : float(v) for n, v in values } } for k, (on, values) in self.lights.items() },
            "doors": { k : float(v) for k, v in self.doors.items() },
            "props": { k : { "shown": shown, "at": at } for k, (shown, at) in self.props.items() },
            "map_time": self.map_time,
            "timeline": None if self.timeline is None else dict(zip(("section", "looping", "playing"), self.timeline)),
        }


def ensure(store, log):
    """Gives `store` a stage if it has none, saved from now on."""

    if not isinstance(store.__dict__.get("_stage", None), Stage):
        store.__dict__["_stage"] = Stage()
    log.track(store)
    log.trackers[store.__name__].ever_been_changed.add("_stage")


def snapshot(store):
    """The stage of `store` as JSON, for the host (crate::stage::Stage)."""

    return json.dumps(store.__dict__["_stage"].snapshot(), sort_keys=True)
