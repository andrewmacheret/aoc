#!/usr/bin/env python3

from heapq import *

from common.util import *


def solve(part, file):
  return reduce(mul, map(itemgetter(0), nlargest(3, Counter(load_ints(file)).items(), key=lambda x: [1,-1][part]*x[1])))


### THE REST IS TESTS ###

if __name__ == "__main__":
  change_dir(__file__)

  test(186276, solve(part=0, file='input-test-1'))
  test(687028804, solve(part=0, file='input-real'))

  test(193050, solve(part=1, file='input-test-1'))
  test(312967830, solve(part=1, file='input-real'))
