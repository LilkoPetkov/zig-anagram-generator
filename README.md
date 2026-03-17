# Simple Zig Anagram Generator

## Overview
Very simple and small program to generate anagrams of names passed from stdin. The name needs to have at least 6 symbols, each of the generated names will have at least 3 symbols.
Example: 
```bash
./generate_anagrams "Arsene Lupin"
Apenunl Sire
```

## The idea?!?
> While reading one of my faviourite books from `Maurice Leblanc`, I got the idea of generating anagrams from names of my favourite characters from the books. Will most likely be used for video game character names.

## Setup
```bash
zig build -Doptimize=ReleaseSmall
```

## Usage
```bash
./zig-out/bin/generate_anagrams "Arsene Lupin"
```
