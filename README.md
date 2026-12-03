# Advent of Code 2016 in Ada

[<img src="ada_logo.svg" width="200">](ada_logo.svg)

Because 8 years (out-of-order) of pain and suffering aren't enough. :grin: The Easter Bunny has stolen the stars that power Santa's sleigh,
and it's our duty to restore them to their rightful place in the sky!

I thought [Day 1 of the 2023 Advent of Code](https://github.com/johnperry-math/AoC2023#day-1-trebuchet)
had the most entertaining paragraph I could recall,
but Day 1 of AoC2016 is far better,
**simply because it calls out the Easter Bunny for the bad dood he is**:

> Santa's sleigh uses a very high-precision clock to guide its movements, and the clock's oscillator is regulated by stars. Unfortunately, the stars have been stolen... by the Easter Bunny. To save Christmas, Santa needs you to retrieve all fifty stars by December 25th.

* Problems in order of appearance
  * 🚕 [Day 1](#-day-1-no-time-for-a-taxicab): No Time for a Taxicab
  * 🚽 [Day 2](#-day-2-bathroom-security): Bathroom Security
  * ◀️ [Day 3](#️-day-3-squares-with-three-sides): Squares With Three Sides
  * 📋 [Day 4](#-day-4-security-through-obscurity): Security Through Obscurity
  * ♟️ [Day 5](#️-day-5-how-about-a-nice-game-of-chess): How About a Nice Game of Chess?
  * 🔊 [Day 6](#-day-6-signals-and-noise): Signals and Noise
  * 🖧 [Day 7](#-day-7-internet-protocol-version-7): Internet Protocol Version 7
  * 🪪 [Day 8](#-day-8-two-factor-authentication): Two-Factor Authentication
  * 📦 [Day 9](#-day-9-explosives-in-cyberspace): Explosives in Cyberspace
  * 🤖 [Day 10](#-day-10-balance-bots): Balance Bots
  * ☢️ [Day 11](#️-day-11-radioisotope-thermoelectric-generators): Radioisotope Thermoelectric Generators

## Problems in order of appearance

### 🚕 Day 1: No Time for a Taxicab

The elves drop you off near Easter Bunny Headquarters,
and you have to find your way there.

In part 1, you count the number of blocks to the HQ.

In part 2, you count the number of blocks to the HQ,
which is actually **the first location you visit twice**.

#### Unusual tools

* Manhattan / taxicab distance

#### Experience

Quite easy, though I got part 2 wrong the first time
because I misunderstood the directions.
The first location you visit twice turns out to be
between end points of the directions.
This becomes clear if you try the example.

### 🚽 Day 2: Bathroom Security

You left in such a rush that you have to use the bathroom!
(I've always wondered why books and movies never seem to consider this.)

In part 1, you follow instructions on how to move your hand
across a keypad that looks like this:
```text
   1 2 3
   4 5 6
   7 8 9
```

In part 2, you arrive at the bathroom and find that
it actually looks like this:
```text
       1
     2 3 4
   5 6 7 8 9
     A B C
       D
```
(Until now you were walking there and imagining the keypad.)

#### Unusual tools

* Manhattan / taxicab distace again
  (to ensure the position you would move to is correct).

#### Experience

I think the only hard part was to get the code to compile.

### ◀️ Day 3: Squares With Three Sides

The walls in a certain room are covered with rows of 3 numbers.

In part 1, you determine how many of the rows specify a valid triangle.

In part 2, you determine how many non-adjacent groups of three numbers **in a column**
specify a valid triangle.

I have no idea why it's called "Squares With Three Sides",
unless perhaps the 6 triangles are arranged as a square
with three numbers in each dimension.

#### Unusual tools

None in particular.

#### Experience

I got part 2 wrong the first time because I skipped forward 9 positions
after rearranging 3 rows.
I needed to skip forward **3** positions.
The 9 came into my head because there were 9 numbers on the row,
but I'm not storing the numbers in a straight list;
I'm storing them in groups of 3.

### 📋 Day 4: Security Through Obscurity

You have to decrypt a list of rooms.
The list is full of decoy data: rooms that aren't real.

In part 1, you sum the sector numbers of the real rooms.

In part 2, you decrypt the remaining rooms and identify the one storing the stolen stars.

#### Unusual tools

See _Experience_.

#### Experience

The only trouble I had with this puzzle was in part 2:
hundreds of rooms remained _even after removing decoy rooms_.
While examining them, I noticed two things:
1. The room names were hilarious.
   I'm telling you, **the Easter Bunny is a bad dood!**
2. Room names used a small, fixed number of words.
   The first one was always a choice from 16 words
   such as "international", "unstable", or "biohazardous".

Pruning rooms that started with those 16 words left only one room.
(Again, I was already pruning the decoy rooms.)
The room's name makes it obvious that that's the one you want.

### ♟️ Day 5: How About a Nice Game of Chess?

You have come to a security door.
You have to generate its 8-character password by iterating an MD5 hash
across the door ID adjoined with an integer index,
starting from 0.
Only "interesting" hashes give information on the password.
A hash is interesting if its first 5 characters are all '0'.

I _think_ the puzzle title is a reference to the 1980s film _War Games_,
where an AI offers a hacker to play chess.
Otherwise, there's nothing chess-related in the puzzle.

#### Unusual tools

Copied & pasted my implementation of the MD5 algorithm
from Day 4 of the 2015 Advent of Code.

#### Experience

Brute force implementation; thank God I had that implementation in 2015.
In 2018 I used GNATColl's implementation,
but I'm glad I had my own version to fall back on.

One observation that the puzzle was silent about (!!!):
interesting hashes can sometimes try to overwrite
characters you've already discovered.
**That's a bad thing**; don't overwrite those characters.

### 🔊 Day 6: Signals and Noise

You've received a message to Santa. It uses a repetition code.

In part 1, you decode the message by finding
the most common character in each column.

In part 2, you decode the message by finding
the least common character in each column.

#### Unusual tools

Nothing in particular.

#### Experience

Pretty easy; nothing major to report, except that
after the example, I expected the puzzle to turn into a real word,
rather than gibberish.


### 🖧 Day 7: Internet Protocol Version 7

You compile a list of "IPv7" network addresses in use at the headquarters
and decide to analyze their capabilities.

In part 1, you determine which addresses support "TLS" (Transport-Layer Snooping),
which has ABBA (Autonomous Bridge Bypass Annotation). Basically,
a 4-character palindrome (not all the same characters) outside brackets,
and no such palindrome inside brackets.

In part 2, you determine which addresses support "SSL" (Super-Secret Listening),
which has ABA (Area-Broadcast Accessor) outside brackets and
a corresponding BAB (Byte Allocation Block) inside brackets.

#### Unusual tools

Nothing in particular.

#### Experience

Part 1 was surprisingly quick. Part 2 is more complicated, and
while searching for ABA I neglected to check carefully enough that
I wasn't entering a bracket-enclosed string.
In order to debug it I had to compare my output with that of
[barnybug's solution on Reddit](https://www.reddit.com/r/adventofcode/comments/5gy1f2/2016_day_7_solutions/)
to find an example IP that I was overcounting.
Once I got to that point it was pretty easy to debug.


### 🪪 Day 8: Two-Factor Authentication

You have to swipe a keycard on a screen to read
the characters to type on a keypad to unlock a door.
Unfortunately, the screen has been smashed, so
you have to divine the characters by studying...
**something**.

In part 1, you count how many pixels would be lit
after following the instructions.

In part 2, you arrange the pixels to display the characters.

#### Unusual tools

This may (?) be the first time I used a discriminated record for the 2016 event.

#### Experience

Part 1 took me a while to write, because I was trying to get the types right.
My first attempt gave a number that was too high, so
I studied it a little more carefully and realized that,
despite taking care to implement both the rectangles and the rotations correctly,
I had completely botched both.

So I implemented a version that also handles the example,
and that helped me work out my issues very quickly.

#### Future consideration

Both rotations use a temporary array to store pixels that rotate off the screen.
While implementing this, it occurred to me that
it might be simpler simply to use a virtual screen
whose dimensions double the actual screen, then copy and paste.
I decided not to do that, but it might be worth an alternate solution.

Another thing to consider would be an animation that shows
the evolution of the screen.

### 📦 Day 9: Explosives in Cyberspace

You come across a file that has been compressed using a simple format:
markers indicate text that needs to be repeated.

In part 1, you determine the size of the uncompressed file
after decompressing it with a "greedy" algorithm,
ignoring markers embedded within a string of text marked for repetition.

In part 2, you determine the size of the uncompressed file
after decompressing it with a "recursive" algorithm,
so that markers embedded within a string of text marked for repetition
are likewise used to repeat what follows.

The name of this puzzle is due to how
the text explodes in size after decompression.

#### Unusual tools

* The first appearance of very large numbers.
  My answer required 34 bits, so I imagine Ada's default 32-bit size integers
  would have choked on it.
* Pretty sure you need recursion for Part 2.

#### Experience

Fun, and relatively easy!
I had to do a little debugging in each part, but
I worked out the recursive algorithm on my own, and
once it worked on the examples, it worked on the puzzle.

### 🤖 Day 10: Balance Bots

Robots are handing numbered microchips to each other,
and eventually depositing them in bins.

In part 1, you work out which robot compares two particular microchips.

In part 2, you compute the product of the chips deposited into bins 0, 1, and 2.

#### Unusual tools

Custom numerical types to distinguish Bins, Bots, and Chips.
That proved useful, too: a compiler error saved my bacon on one occasion.

#### Experience

A bit frustrating when it didn't work:
* I had issues allocating the correct number of bins and bots.
  I solved that by determining the maxmimum value of each,
  adding a first pass through the data for bots.
* I had issues understanding the goal: how do we determine which bot
  compares the two chips? In the end I went with the assumption
  that the first bot to handle those two chips is the only bot to handle them,
  or at least the only one that matters.

Once I finished worrying over the types and implementing the logic,
hwoever, everything worked out correctly on the first try.


### ☢️ Day 11: Radioisotope Thermoelectric Generators

You find yourself at the bottom of a column of four floors
that contain radioactive thermoelectric generators
that generate a shield when powered by a chip associated with the same element.
Unfortunately, the chips aren't shielded yet, and will be fried
if left in the same room as another generator without their own generator.

In part 1, you determine the minimum number of steps required
to move all chips and generators to the top floor.

In part 2, you do the same after discovering that there are
chips and generators for two more elements.

#### Unusual tools

* Custom types everywhere FTW!
* Our first BFS for 2016!
* A very unusual check for equivalent states! (see below)

#### Experience

What a nightmare. I really don't think this should have been a puzzle for day 11.
The rules are a bit hard to follow; the states are complex --
if a chip is on the same floor as a generator, then
its own generator must also be present --
regular BFS will take for ever, and -- worst of all --
quite a lot of people managed to get the correct answer
simply working it out by hand.

Perhaps I'd have solved it eventually, but after 3-4 hours I gave up
and looked at
[the Reddit page of solutions and hints](https://www.reddit.com/r/adventofcode/comments/5hoia9/2016_day_11_solutions/).
My jaw dropped upon reading p_tseng's hint for checking state equivalence
-- we were expected to figure _that_ out on day 11?
**How does one even implement that reasonably simply?**
It's one of those things that's easier to put into words with an
than to put into code.

Perhaps there's a better way; I dunno.
Some people mention A*, which I relearn often enough to forget it,
so I didn't feel like re-learning it again,
but in any case I don't remember seeing any mention of a good heuristic.

After going to bed and mulling over it all night and day,
I finally thought of a way to implement the state equivalence
in a manner that's relatively simple:
```text
    if the first state's elevator is on a floor different from the second's
    then
       return false
    for each element in the first state
       for each object -- i.e., chip, generator
          find where the element's object lies
          if the chip is found
             but the second state does not have a chip and generator
                 in the same locations this one does
                 (not necessarily of the same element)
          then
             return false
    return true
```
A couple of notes on my approach:
* I added a check for the elevator, since that would seem to be an essential
  aspect of the state, though I don't remember that in the hint I read.
* I added a check for whether the chip is found.
  Originally I did that because I was running the example
  as well as the puzzle for part 1, and
  the example doesn't have as many elements.
  That check turned out to be a godsend for part 2, where
  we add even more elements.

To sum it up: I hope day 12 ends up being a relief from day 11!

