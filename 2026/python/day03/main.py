#!/usr/bin/env python3

from common.util import *

def solve(part, file):
  S = load_set(file)

  def op(a, b):
    (x1, y1), (x2, y2) = a, b
    dx, dy = x2 - x1, y2 - y1
    return (dx >= 0 if part else dx == 0) and dy > 0 and (x1 - dy, y1 + dx) in S and (x2 - dy, y2 + dx) in S

  return sum(starmap(op, combinations(sorted(S), 2)))


### THE REST IS TESTS ###

if __name__ == "__main__":
  change_dir(__file__)

  test(1, solve(part=0, file='input-test-1-1'))
  test(1, solve(part=0, file='input-test-1-2'))
  test(1, solve(part=0, file='input-test-1-3'))
  test(1, solve(part=0, file='input-test-1-4'))
  test(2, solve(part=0, file='input-test-1-5'))
  test(2, solve(part=0, file='input-test-1-6'))
  test(2, solve(part=0, file='input-test-1-7'))
  test(2, solve(part=0, file='input-test-1-8'))
  test(5, solve(part=0, file='input-test-1-9'))
  test(30, solve(part=0, file='input-test-1-10'))
  test(314, solve(part=0, file='input-real'))

  test(1, solve(part=1, file='input-test-2-1'))
  test(1, solve(part=1, file='input-test-2-2'))
  test(1, solve(part=1, file='input-test-2-3'))
  test(1, solve(part=1, file='input-test-2-4'))
  test(6, solve(part=1, file='input-test-2-5'))
  test(6, solve(part=1, file='input-test-2-6'))
  test(5, solve(part=1, file='input-test-2-7'))
  test(196, solve(part=1, file='input-test-2-8'))
  test(1596, solve(part=1, file='input-real'))
