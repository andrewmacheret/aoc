#!/usr/bin/env python3

import z3

from common.util import *


def parse_line(line):
  if m := re.match(r'(.+) is at (.+),(.+)', line):
    a, x, y = m.groups()
    return (a, '@', (int(x), int(y)))
  elif m := re.match(r'(.+) is (.+),(.+) from (.+)', line):
    a, x, y, b = m.groups()
    return (a, 'r', (int(x), int(y)), b)
  elif m := re.match(r'(.+) is between (.+) and (.+)', line):
    a, b, c = m.groups()
    return (a, 'b', b, c)
  else:
    raise Exception(f'couldnt parse line: {line}')


def solve_axis(parsed, axis, target_name):
  opt = z3.Optimize()
  v = {}

  def var(name):
    if name not in v:
      v[name] = z3.Int(f'{name}_{axis}')
    return v[name]

  for a, t, *b in parsed:
    va = var(a)
    if t == '@':
      opt.add(va == b[0][axis])
    elif t == 'r':
      delta, other = b
      opt.add(va == var(other) + delta[axis])
    elif t == 'b':
      n1, n2 = b
      opt.add_soft(2 * va == var(n1) + var(n2))

  assert opt.check() == z3.sat
  return opt.model().eval(v[target_name]).as_long()


def solve(part, file):
  parsed = [parse_line(line) for line in load(file)]
  target = 'SHOVEL' if part == 0 else 'X'
  return (
      solve_axis(parsed, 0, target),
      solve_axis(parsed, 1, target),
  )


### THE REST IS TESTS ###

if __name__ == '__main__':
  change_dir(__file__)

  test((10185, 13797), solve(part=0, file='input-test-1'))
  test((10475, 11012), solve(part=0, file='input-real'))

  test((14327, 13754), solve(part=1, file='input-real'))
