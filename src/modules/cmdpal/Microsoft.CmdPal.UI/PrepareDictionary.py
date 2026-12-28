# Copyright (c) Microsoft Corporation
# The Microsoft Corporation licenses this file to you under the MIT license.
# See the LICENSE file in the project root for more information.

"""Build the optional offline English-Chinese index from the ECDICT submodule."""

import csv
import re
import shutil
import sys
from collections import defaultdict
from pathlib import Path


HEADWORD = re.compile(r"[a-z][a-z0-9 '-]{0,95}")
CHINESE = re.compile(r"[\u3400-\u9fff]")


def clean(text):
    return " ".join(text.replace(r"\n", "；").replace(r"\r", "").split())


def read_entries(source):
    entries = {}
    forms = {}
    with source.open(encoding="utf-8-sig", newline="") as data:
        for row in csv.DictReader(data):
            word = " ".join(row["word"].lower().split())
            if not HEADWORD.fullmatch(word):
                continue
            meaning = clean(row["translation"])
            if not CHINESE.search(meaning):
                continue
            if word not in entries or word == row["word"]:
                entries[word] = (clean(row["phonetic"]), meaning)

            # Inflections only fill gaps. Prefer a word's own definition when present.
            for pair in row["exchange"].lower().split("/"):
                tag, _, form = pair.partition(":")
                if tag in ("s", "p", "d", "i", "3", "r", "t") and HEADWORD.fullmatch(form):
                    forms.setdefault(form, word)

    for form, word in forms.items():
        entries.setdefault(form, ("", word + " · " + entries[word][1]))
    return entries


def build(source, target):
    entries = read_entries(source / "ecdict.csv")
    if not entries:
        raise ValueError("ECDICT has no English-Chinese entries")

    # TranslationFallback reads only the file for a query's first two letters.
    buckets = defaultdict(list)
    for word, (phonetic, meaning) in sorted(entries.items()):
        prefix = word[:2] if len(word) > 1 and word[1].isalpha() else word[0]
        buckets[prefix].append(f"{word}\t{phonetic}\t{meaning}\n")

    target.mkdir(parents=True, exist_ok=True)
    for prefix, lines in buckets.items():
        with (target / (prefix + ".tsv")).open("w", encoding="utf-8", newline="\n") as output:
            output.writelines(lines)

    # The build uses the license as its completion marker.
    shutil.copyfile(source / "LICENSE", target / "LICENSE.txt")
    print(f"Indexed {len(entries)} English-Chinese entries")


if __name__ == "__main__":
    build(Path(sys.argv[1]), Path(sys.argv[2]))
