#!/usr/bin/env python3
"""strip_wp.py — strip LLM chat artifacts from an Umbra white-paper transcript.

Usage:
    python3 strip_wp.py <input> <output>

Removes, with counts reported:
  - "Thought for N seconds" headers (### Thought for a moment variants)
  - Bare "1"/"2"/"3"/"edit" line pairs (model's turn-picker buttons)
  - Trailing "Want me to ..." / "The ... is now assembled..." assistant offers
  - Duplicated section bodies collapse is NOT attempted — this tool only strips
    conversational scaffolding; consolidation is a human/LLM editorial task and
    the results live in clean/ (see README).
The original file is never modified.
"""
import re
import sys

THOUGHT = re.compile(r'^#{1,4}\s*Thought for\b.*$', re.I)
PICK = re.compile(r'^\s*(1|2|3|all|all of the above)\s*$')
EDIT = re.compile(r'^\s*edit\s*$', re.I)
OFFER = re.compile(r'^(Want me to|The (complete |full )?.* (is now|are complete)|Both (RFCs|papers) are complete|Here (are|is) (all|the|both))', re.I)


def main(inp, outp):
    with open(inp, encoding='utf-8') as f:
        lines = f.read().splitlines()

    kept, removed = [], {'thought': 0, 'pick': 0, 'offer': 0}
    i = 0
    while i < len(lines):
        l = lines[i]
        if THOUGHT.match(l):
            removed['thought'] += 1
            i += 1
            continue
        if PICK.match(l) and i + 1 < len(lines) and EDIT.match(lines[i + 1] or ''):
            removed['pick'] += 1
            i += 2  # drop the "1" and the "edit"
            continue
        if OFFER.match(l):
            removed['offer'] += 1
            # drop the offer line and any immediately following list items
            i += 1
            while i < len(lines) and (lines[i].strip().startswith(('1.', '2.', '3.')) or not lines[i].strip()):
                i += 1
            continue
        kept.append(l)
        i += 1

    with open(outp, 'w', encoding='utf-8') as f:
        f.write('\n'.join(kept) + '\n')
    print(f"stripped {removed['thought']} thought headers, "
          f"{removed['pick']} pick/edit pairs, {removed['offer']} assistant offers")
    print(f"{len(lines)} lines in -> {len(kept)} lines out -> {outp}")


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])