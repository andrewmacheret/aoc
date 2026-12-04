#!/usr/bin/env python3

from common.util import *


def shortest_code(line):
  A = [(i, c) for i, c in enumerate(line) if c != '?']
  for r in count(1):
    code = ['?'] * r
    for i, c in A:
      x = i % r
      if code[x] == '?':
        code[x] = c
      elif code[x] != c:
        break
    else:
      return r

def solve(part, file):
  data = load(file)
  return sum(map(shortest_code, [''.join(data)] if part else data))


### THE REST IS TESTS ###

if __name__ == "__main__":
  change_dir(__file__)

  test(16, solve(part=0, file='input-test-1'))
  test(8023, solve(part=0, file='input-real'))

  test(16, solve(part=1, file='input-test-2'))
  test(1524, solve(part=1, file='input-real'))
