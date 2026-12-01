# Logic for Programming: Hashi Puzzle Solver

Project for the **Logic for Programming (LP)** course at Instituto Superior Técnico, 2021/2022.

Written in **Prolog**, it implements the core of a solver for **Hashi** (*Hashiwokakero*, "build bridges") puzzles.

## Course Objectives

- Understand the components of a logic
- Build proofs in a deductive system
- Learn the basics of automated reasoning
- Write programs using the logic programming paradigm

## The Puzzle

A Hashi puzzle is a grid of islands, each showing how many bridges it must have. The goal is to connect the islands with bridges so that:

- each island has exactly the number of bridges shown on it
- there are at most two bridges between any two islands
- bridges are only horizontal or vertical, and never cross islands or other bridges
- every island can be reached from every other island

A puzzle is represented as a list of rows, where `0` is an empty cell and a positive number is an island:

```prolog
[[4, 0, 0, 0, 0, 0, 3],
 [0, 0, 0, 0, 0, 0, 0],
 [0, 0, 1, 0, 1, 0, 0],
 [0, 0, 0, 0, 0, 0, 0],
 [0, 0, 0, 0, 0, 0, 0],
 [0, 0, 3, 0, 4, 0, 2],
 [4, 0, 0, 2, 0, 0, 0]]
```

## What It Does

The solver keeps a **state**: for each island, its neighbours and the bridges built so far. The main predicates are:

| Predicate | Purpose |
|---|---|
| `ilhas/2` | Finds every island in the puzzle, in reading order |
| `vizinhas/3` | Finds an island's neighbours: islands in the same row or column with no island or bridge in between |
| `estado/2` | Builds the initial state from the list of islands |
| `posicoes_entre/3`, `cria_ponte/3` | Compute the cells between two islands and create a bridge |
| `caminho_livre/5` | Checks whether a new bridge blocks the path between two other islands |
| `actualiza_vizinhas_apos_pontes/4` | Removes neighbours that a new bridge has cut off |
| `trata_ilhas_terminadas/2` | Detects islands that already have all their bridges and marks them as finished |
| `junta_pontes/5` | Adds bridges between two islands and updates the whole state |

## Example

```prolog
?- puzzle_publico(2, Puz), ilhas(Puz, Ilhas), estado(Ilhas, Estado),
   junta_pontes(Estado, 2, ilha(4,(1,1)), ilha(4,(7,1)), Novo),
   maplist(writeln, Novo).

[ilha(4,(1,1)),[ilha(3,(1,7)),ilha(4,(7,1))],[ponte((1,1),(7,1)),ponte((1,1),(7,1))]]
[ilha(3,(1,7)),[ilha(4,(1,1)),ilha(2,(6,7))],[]]
[ilha(1,(3,3)),[ilha(1,(3,5)),ilha(3,(6,3))],[]]
...
[ilha(4,(7,1)),[ilha(4,(1,1)),ilha(2,(7,4))],[ponte((1,1),(7,1)),ponte((1,1),(7,1))]]
[ilha(2,(7,4)),[ilha(4,(7,1))],[]]
```

Two bridges are added between the islands at (1,1) and (7,1), and both entries in the state are updated.

## Running

With [SWI-Prolog](https://www.swi-prolog.org/) installed:

```bash
swipl Projeto.pl puzzles_publicos.pl
```

```prolog
?- puzzle_publico(2, Puz), ilhas(Puz, Ilhas), maplist(writeln, Ilhas).
```

## Repository Structure

```
Projeto.pl            # The solver
codigo_comum.pl       # Helper predicates provided by the course
puzzles_publicos.pl   # Example puzzles
testesPublicos.pl     # Public test cases
projectoLP_21_22.pdf  # Project statement (Portuguese)
```
