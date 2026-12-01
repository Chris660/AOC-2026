#!/usr/bin/python3

import math

with open ('input', 'r') as fh:
    counts = dict()
    for line in fh:
        id = int(line)
        if id in counts:
            counts[id] = counts[id] + 1
        else:
            counts[id] = 1

    ordered_counts = sorted(counts.items(), key = lambda x: x[1])

    print ("bottom:", math.prod([x[0] for x in ordered_counts[0:3]]))
    print ("top:", math.prod(x[0] for x in ordered_counts[-3:]))
