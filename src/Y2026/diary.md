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

## [Day 6](Days/Day6.hs)

### Part 1

To find the center coordinate, we exploit our knowledge of the side length of
the square grid. Because the grid is in a square, the side length must be the
sqrt of the number of nodes minus one. Next, we know that the center coordinate
must be `sideLength` units of Manhattan distance from each corner. We take an
intersection of all such points, to find the unique center

```Haskell
-- exploit that the center is the only coordinate that has a Manhattan distance of
-- "sidelength" from all four corners
center = foldl' intersect (M.keys m) sideLengthFromCorners

-- get a list of all coordinates that are distance "sidelength" from a corner
sideLengthFromCorners = map (withinDist sideLength) corners
```

### Part 2

This part was much harder. At first, it doesn't seem like there is enough
information to solve at all because when we try to apply the same technique as
in part 1 &mdash; finding the intersection of all coordinates sets that are a
known distance from the given points &mdash; we are left with multiple possible
solutions. The issue is that the "Manhattan set" of all points with Manhattan
distance $d$ to a point $p$ forms a diamond shape. If the mutual intersection of
these Manhattan sets fall on the same line, then the solution is
underdetermined. Therefore, the naive strategy of measuring the distance from
each $p_i$ to the node labeled 2026 (and then finding the intersection of the
Manhattan sets) is not good enough on its own. This naive approach is a form of
[trilateration](https://en.wikipedia.org/wiki/Trilateration).

Instead, the correct strategy is to find the coordinate value of a single
corner. We already know the corners' labels from part 1, so when we use the
previously described manahattan set intersection approach to get a list of
possible coordinates for each corner, we can then infer which ones work using
our knowledge of the grid side length:

```Haskell
-- from the list of coordinates (from trilateration) describing the possible location of the principalCorner,
-- only one coordinate has adjacent corners of distance sidelength that match entries in our candidateCorners
-- list
pcCoord =
  find
    ( \(x, y) ->
        any
          id
          [ all id $ map (`elem` candidateCorners) [(x - n, y - n), (x - n, y), (x, y - n)],
            all id $ map (`elem` candidateCorners) [(x + n, y + n), (x + n, y), (x, y + n)],
            all id $ map (`elem` candidateCorners) [(x + n, y - n), (x + n, y), (x, y - n)],
            all id $ map (`elem` candidateCorners) [(x - n, y + n), (x - n, y), (x, y + n)]
          ]
    )
    $ trilaterate m fixed principalCorner
-- we will find the coordinates of this arbitrary corner:
principalCorner = corners !! 0
-- every possible location of a corner that isn't the principal corner
candidateCorners = concat $ map (trilaterate m fixed) $ drop 1 corners
```

For some visual intuition of what is happening here, I made a graph of all the
possible locations of each corner given by trilateration, and then the correct
coordinates labeled

<img src="resources/day6_corners.png" width="450" height="450">

Given an additional coordinate value, we can then trilaterate the target value:

```Haskell
-- trilaterate with our known corner
sols = case pcCoord of
  Just c -> trilaterate m ((principalCorner, c) : fixed) target
  Nothing -> error "no coord found for principal corner"
```

## [Day 7](Days/Day7.hs)

### Part 1

The first part of day 7 was extremely straightforward because, when graphed, the
path from "SHOVEL" to any defined node, contained no cyclic dependencies. If we
were to make a dependency tree on "SHOVEL" it may look something like this:

```
a  b  c   d   e 
 \ | /     \ /
   f        g 
    \      / 
     SHOVEL
```

The acyclic nature of this graph, makes evaluating SHOVEL easy because we can
recursively evaluate and resolve each child node in sequence. Part 2 was not so
kind.

### Part 2

Part 2 was a full-blown linear system. It had a dependency graph that looked
something like

```
a   ----   b  -- c
 \         |  /  |  
  d        e  -- f
    \    /
       X
```

With some sections becoming almost or entirely fully-connected. In the spirit of
Christmas, I tried to avoid performing a matrix solve with my
[linear algebra library](../Util/LA.hs) because that felt like cheating. Linear
algebra is real math, and these solutions are supposed to be more widely
accessible. However, I eventually gave up on writing a bespoke solution and was
instead forced to solve a nearly 1000 x 1000 matrix with a call to a very slow
Gauss-Jordan elimination library function. My proposed technique before giving
up was to resolve all acyclic portions of the graph before searching for
variables I could resolve with a single cycle. The idea was that if, after
resolving all the acyclic portions, I could find a chunk of the graph that had
only a singular circular dependency, I could solve the cyclic variable

$$
x_k = a_k x_k + \sum_{i \neq k} a_i x_i
$$

with

$$
x_k = \frac{1}{1-a_k}\sum_{i \neq k} a_i x_i
$$

The hope was that by solving $x_k$, I could continue to solve other variables
with acyclic dependencies on $x_k$, and trigger a chain-reaction of easy solves.
My code worked in testing and effectively dealt with cases like

```
        f - e
        |   |
a - b - c - d
|
X
```

where `c` effectively depends on its own value. Unfortunately, it failed in
situations where the graph became more connected. My puzzle input did not permit
such a solution, and thus I was forced to resort to more cookie-cutter linear
techniques (ie. a matrix solve). To be honest, next time I find myself with the
option to create a bespoke linear solver, I won't do it. Writing these types of
programs is seriously hard work, and established techniques accomplish the same
result (even if they aren't in the spirit of advent).

## [Day 8](src/Days/Day8.hs)

### Part 1

I solved naively like in the example. I didn't expect this to work for part 2,
but it took 3 minutes and unlocked the second part.

### Part 2

The revealed second half of the puzzle did not surprise me in the slightest. I
was actually considering how to go about solving for much larger inputs as I was
generating the naive method for the first part. My idea is to identify each
letter requested for the output individually. For the $n$th letter of output at
position $i_n$, we first solve for how many steps it takes to generate an input
that long. This can be done by using the inverse of the
[triangle equation](https://en.wikipedia.org/wiki/Triangular_number)

$$
T_n = \frac{n(n+1)}{1}
$$

$$
T_n^{-1}(x) = \frac{-1 + \sqrt{1 + 8x}}{2}
$$

From there, we have to figure out how far $i_n$ is from the end of output after
the $k = \ceil{T_n^(-1)(i_n)}$-th step. I do that calculation with

```Haskell
        -- This is the number of steps it takes to generate i_n
        steps = ceiling $ inv $ fromIntegral i

        -- distance of the ith character from the end of the step
        -- this distance should match where the character was from the start of the previous step
        di = (t $ fromInteger $ steps) - i
```

We now know that the $n$th character at position $i_n$ must have appeared `di`
indices after $k$. To verify this behavior, check the example provided on the
problem:

```
Step 10:
abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccde
         ^^^^^^^^^^                               vvvvvvvvvv
abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccd
```

notice that the `d` which appears at the end of the 10-th fold, comes from the
10th position in the sequence. This is the exact recurrence relation I exploit
with

```Haskell
next = fromIntegral steps + di - m
```

I subtract $m$ which is the length of the seed because it isn't part of the
recurrence, but it is still included in the indexing according to the problem.

By recursing on `next`, we eventually obtain an index that is small enough to
solve naively. I repeat this process for every character in the final output
sequence

```Haskell
map back [start - m .. start + len - m - 1]
```
