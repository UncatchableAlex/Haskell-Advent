# 2026 Analyses

## Day 1

Easy solve with a sorted histogram. To make histograms in Haskell, I like the
accumArray function from Data.Array. They even give a histogram example in the
[docs for that function](https://hackage.haskell.org/package/array-0.5.8.0/docs/Data-Array.html#v:accumArray)!
We can then filter the histogram for nonzero entries, sort (ascending for part
1, descending for part 2), and sum the first 3 elements.

## Day 2

The idea is that we assign every color in the sequence a numerical value: 0 for
r, 1 for o, 2 for y, and so on. From there we can calculate the distance from
one color to the next easily. From there we can fold on this one magic function:

```
f (acc, pos) next = (acc + next - pos + 6 * (fromEnum $ next <= pos), next)
```

The idea is that if the position of the next color is on the next "roygbv"
sequence, then we must first jump to the end of the current "roygbv" sequence.
For example, if the current color is 'o' and the next color in program is 'r',
then the program must jump "ygv" (thus completing the current "roygbv") before
continuing onto the next "r" of the next "roygbv". In total, this is expressed
as the difference in indices `(next - pos)` plus the distance into the next
"roygbv" the sequence must jump `+ 6`. A simple fold then generates our result
(note that a `foldr` would have also been acceptable here, but would generate a
bigger thunk on larger inputs).

The crucial insight for part 2 is that the longest program will always look like
r...rv...vb...bg...gy...y...o...o. So, we just sort the input in that order
before solving it like part 1. There is certainly a better way to do this
involving a histogram which could generate a result in a single linear pass, but
an $n\lg n$ solution is more than good enough for us.
