"""Rebuild docs/credits.json now (the release task does it too): see tools/wfa/credits.py.
args: none."""
from wfa import credits


def run(args, rep):
    return credits.build(rep)
