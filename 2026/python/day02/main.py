#!/usr/bin/env python3

from common.util import *

W = dict(zip('roygbv', count()))
O = dict(zip('rvbgyo', count()))

def solve(part, file):
  P = load(file)[0]
  P = sorted(P, key=O.__getitem__) if part else P
  return reduce(lambda pos, c: pos + ((W[c] - (pos % 6)) % 6 or 6), P, initial=0)


### THE REST IS TESTS ###

if __name__ == "__main__":
  change_dir(__file__)

  test(16, solve(part=0, file='input-test-1-1'))
  test(11, solve(part=0, file='input-test-1-2'))
  test(30, solve(part=0, file='input-test-1-3'))
  test(35, solve(part=0, file='input-test-1-4'))
  test(3686, solve(part=0, file='input-real'))

  test(32, solve(part=1, file='input-test-2-1'))
  test(33, solve(part=1, file='input-test-2-2'))
  test(55, solve(part=1, file='input-test-2-3'))
  test(103, solve(part=1, file='input-test-2-4'))
  test(5995, solve(part=1, file='input-real'))
