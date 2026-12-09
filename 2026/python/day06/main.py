#!/usr/bin/env python3

from common.util import *


TRANSFORMS = [
  (lambda x, y: (x, y)),
  (lambda x, y: (x, -y)),
  (lambda x, y: (-x, y)),
  (lambda x, y: (-x, -y)),
  (lambda x, y: (y, x)),
  (lambda x, y: (y, -x)),
  (lambda x, y: (-y, x)),
  (lambda x, y: (-y, -x)),
]

def get_deltas(coord1, coord2):
  x1, y1 = coord1
  x2, y2 = coord2
  return x1 - x2, y1 - y2

def parse_nums(line):
  return [*map(int, re.findall(r'\d+', line))]

def solve(part, real_coords, goal, file):
  data = load(file)

  G = defaultdict(set)

  for line in data:
    a, *b = parse_nums(line)
    for x in b:
      G[a].add(x)
      G[x].add(a)

  if part == 0:
    H = defaultdict(set, {k: v.copy() for k, v in G.items()})
    while len(H) > 1:
      A = [a for a,b in H.items() if len(b) < 4]
      for a in A:
        for x in H[a]:
          H[x].remove(a)
        del H[a]
    return next(iter(H))

  corner = next(a for a in G if len(G[a]) == 2)
  node = next(iter(G[corner]))
  coords = {corner: (x := 0, 0)}
  while len(G[node]) > 2:
    coords[node] = (x := x + 1, 0)
    node = next(b for b in G[node] if b not in coords and sum(c not in coords for c in G[b]) < 3)
  coords[node] = (x := x + 1, 0)

  edge = set(coords)

  while edge:
    next_edge = set()
    for a in edge:
      coord = coords[a]
      for b in G[a]:
        if b not in coords:
          coords[b] = (coord[0], coord[1] + 1)
          next_edge.add(b)
    edge = next_edge

  for f in TRANSFORMS:
    (dx1, dy1), (dx2, dy2), (dx3, dy3) = map(get_deltas, (f(*coords[1]), f(*coords[2]), f(*coords[3])), real_coords)
    if dx1 == dx2 == dx3 and dy1 == dy2 == dy3:
      x, y = coords[goal]
      return (x - dx1, y - dy1)



### THE REST IS TESTS ###

if __name__ == "__main__":
  change_dir(__file__)

  test(6, solve(part=0, real_coords=[], goal=0, file='input-test-1'))
  test(246, solve(part=0, real_coords=[], goal=0, file='input-real'))

  test((12, 22), solve(part=1, real_coords=[(11,20), (10,22), (12,20)], goal=7, file='input-test-1'))
  test((46, 38), solve(part=1, real_coords=[(47,30), (29,59), (56,35)], goal=2026, file='input-real'))
