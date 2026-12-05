#!/usr/bin/env python3

from common.util import *

def parse_op(op):
  if m := re.match(r'\[(\d)\]', op):
    t = m.group(1)
    return lambda s: t if s == '0' else s + t
  elif m := re.match(r'\[\*(\d)\]', op):
    t = m.group(1)
    return lambda s: s if s == '0' else str(int(s) * int(t))
  elif m := re.match(r'\[/(\d)\]', op):
    t = m.group(1)
    return lambda s: s if s == '0' else str(int(s) // int(t))
  elif m := re.match(r'\[(\d)->(\d)\]', op):
    t = m.group(1)
    u = m.group(2)
    return lambda s: s.replace(t, u)
  elif op == '[bksp]':
    return lambda s: '0' if len(s) <= 1 else s[:-1]
  elif op == '[oct]':
    return lambda s: oct(int(s))[2:]
  else:
    raise Exception(f'Unexpected op: {op}')

def solve(part, file):
  ops = list(map(parse_op, load(file)[0].split()))

  S = set([0])

  if part == 0:
    for a,b,c in product(ops, repeat=3):
      S.add(int(a(b(c('0')))))
  else:
    q = set(S)
    while q:
      next_q = []
      for x in q:
        for op in ops:
          y = int(sy := op(str(x)))
          if len(sy) <= 4 and y not in S:
            S.add(y)
            next_q.append(y)
      q = next_q

  return sum(S)


### THE REST IS TESTS ###

if __name__ == "__main__":
  change_dir(__file__)

  test(4268, solve(part=0, file='input-test-1'))
  test(16122, solve(part=0, file='input-real'))

  test(35332647, solve(part=1, file='input-test-1'))
  test(41730060, solve(part=1, file='input-real'))
