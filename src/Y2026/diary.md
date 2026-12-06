# 2026 Analyses

## [Day 1](Days/Day1.hs)

Easy solve with a sorted histogram. To make histograms in Haskell, I like the
accumArray function from Data.Array. They even give a histogram example in the
[docs for that function](https://hackage.haskell.org/package/array-0.5.8.0/docs/Data-Array.html#v:accumArray)!
We can then filter the histogram for nonzero entries, sort (ascending for part
1, descending for part 2), and sum the first 3 elements.

## [Day 2](Days/Day2.hs)

### Part 1

First we assign a numerical value to every color in the robot's program: 0 for
r, 1 for o, 2 for y, and so on. From there we can calculate the distance from
one color to the next easily by folding on this one magic function:

```
f (acc, pos) next = (acc + next - pos + 6 * (fromEnum $ next <= pos), next)
```

The idea is that if the position of the next color is on the next "roygbv"
sequence, then we must first jump to the end of the current "roygbv" sequence.
For example, if the current color is 'o' and the next color in program is 'r',
then the program must jump "ygv" (thus completing the current "roygbv") before
continuing onto the "r" of the next "roygbv". A jump of this type is expressed
as the difference in indices `(next - pos)` plus the distance into the next
"roygbv" the sequence must jump `+ 6`. A simple fold then generates our result.
Note that a `foldr` would have also been acceptable here but would generate a
bigger thunk.

### Part 2

The crucial insight for part 2 is that the longest program will always look like
r...rv...vb...bg...gy...y...o...o. So, we just sort the input in that order
before solving it like part 1. There is certainly a better way to do this
involving a histogram and a single linear pass, but an $n\lg n$ solution is more
than sufficient for our purposes.

## [Day 3](Days/Day3.hs)

### Part 1

The crucial insights:

<ol>
 <li>
Each square only has a single upper-lefthand vertex. Given a candidate vertex
$v_\text{ul}$, we will test whether it is the sole upper-lefthand vertex
of a square $S$.

```Haskell
left <- [j | j <- [scol .. ecol], arr ! (i, j) == '#']
```

</li>
<li>
For $v_\text{ul}$ to be an upper-lefthand vertex, it must share a row
with the upper-righthand vertex $v_\text{ur}$. We will test every tree
to the right of $v_\text{ul}$ on its row as a candidate for $v_\text{ur}$.

```Haskell
right <- [j | j <- [left + 1 .. rightBound], arr ! (i, j) == '#']
```

</li>
<li>
The edges $v_\text{ul}$ and $v_\text{ur}$ completely determine $S$. We
can easily check the locations of the bottom two vertices to see if they
contain trees.

```Haskell
... $ arr ! (i + diff, left) == '#' && arr ! (i + diff, right) == '#'
```

</li>
<li>
When evaluating candidates for $v_\text{ur}$, we don't need to check *every*
spot to the right of $v_{ul}$ on its row. If the horizontal difference between
$v_\text{ul}$ and $v_\text{ur}$ is greater than the vertical distance between
$v_\text{ul}$ an the bottom of the grid, then $S$ won't fit. We can therefore
impose an upper bound on the max column in which $v_\text{ur}$ may exist:

```Haskell
let rightBound = min rows (rows + left - i)
right <- [j | j <- [left + 1 .. rightBound], arr ! (i, j) == '#']
```

</li>
</ol>

### Part 2

The idea is the same as in part 1 except that we cannot depend on $v_\text{ul}$
an $v_\text{ur}$ to share a row. Instead, we must test every combination of
$v_\text{ul}$ and $v_\text{ur}$ such that $v_\text{ul}$ is "above" and to the
left of $v_\text{ur}$. More technically, this means for $v_\text{ul} = (i,j)$
and $v_\text{ur} = (ii,jj)$, we have:

```Haskell
(i <= ii && j < jj)
```

The other two corners are then tested for trees with:

```Haskell
-- the other two corners contain trees:
   (i - diffj, j + diffi) `S.member` treeSet
&& (ii - diffj, jj + diffi) `S.member` treeSet
```

where

```Haskell
(diffi, diffj) = (i - ii, j - jj)
```

## [Day 4](Days/Day4.hs)

<p>
Today was satisfying because a single function could be used to satisfy both
parts, even if implemented poorly. The first trick is to turn the puzzle into a
decision problem: Given barcode $B$ and length $i$, can $B$ be represented by a
pattern $p$ of length $i$? Once we solve the decision version, we can check every
$i \in \{0,\ldots, |B|\}$
</p>
<p>

To solve the decision problem, we compare the $j$'th position in the $n$'th
repetition of the pattern (of size $i$) across all $n$s. For example in the
barcode `??bg?v??`, we try $i = 3$ and get

```
n =     0   1   2
B =    ??b g?v ??
j^:    ^   ^   ^
```

When $j=0$ we see that $p_0$ must be 'g' because the $0$th element in each
repetition is either 'g' or '?'. When we repeat the process for $j=1$, we get
that $p_1$ can be anything. However, when we try $j=3$ we get a contradiction:

```
n =     0   1   2
B =    ??b g?v ??
j^:      ^   ^
```

$p[2]$ must be both 'b' and 'v'. But it can't be both, so $i = 3$ is impossible.

</p>

<p>
I implement this logic in my code with:

```Haskell
-- are they identical, the elements spaced i units apart and offset by j?
identicalAcrossHops j =
  let hopSet = nub [arr ! k | k <- [j, j + i .. maxi + j], k < len]
   in length hopSet == 1 || (length hopSet == 2 && '?' `elem` hopSet)
```

</p>

## [Day 5](Days/Day5.hs)

Today was an excellent day for all Haskell users who enjoy writing parsers! The
most idiomatic way to approach Day 5, in my opinion, is to write a parser that
converts the input into a list of functions. From there, part 1 was a one-liner:

```Haskell
-- just combine every 3 possible combos of our buttons
part1 :: [Int -> Int] -> Int
part1 fs = sum $ nub $ [(f3 . f2 . f1) 0 | f1 <- fs, f2 <- fs, f3 <- fs]
```

For the second part, a simple memoized BFS was sufficient. For the memoization
data structure, I selected a flag array of length 10000, sufficient to cover all
four-digit numbers.

Surprisingly, the hardest part of today was figuring out how to write the
`replace` function for substituting individual digits in a number. Sure you
could just convert to a string, but that is slow and lame. Instead I wasted a
bunch of time writing a math version and then even more time debugging my entire
solution because `replace` had a nasty edge case that I had failed to spot.
Oops.
