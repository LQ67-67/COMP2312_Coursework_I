# COMP2312 Coursework I — Vigenère Cipher & Frequency Analysis in Haskell

[![Language](https://img.shields.io/badge/Language-Haskell-5e5086?logo=haskell&logoColor=white)](https://www.haskell.org/)
[![Course](https://img.shields.io/badge/Course-COMP2312%20Programming%20III-blue)](https://www.southampton.ac.uk/)
[![Institution](https://img.shields.io/badge/Institution-University%20of%20Southampton-red)](https://www.southampton.ac.uk)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![Status](https://img.shields.io/badge/Status-Completed-success)]()

> **A functional implementation of polyalphabetic substitution and cryptanalysis primitives, written entirely in the Haskell standard Prelude.**

---

## Table of Contents

- [Overview](#overview)
- [Coursework Specifications at a Glance](#coursework-specifications-at-a-glance)
- [Repository Structure](#repository-structure)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
- [Usage](#usage)
- [Assessment A1 — Vigenère Cipher](#assessment-a1--vigenère-cipher)
- [Assessment A2 — Frequency Analysis](#assessment-a2--frequency-analysis)
- [Design Decisions & Implementation Notes](#design-decisions--implementation-notes)
- [Testing & Verification](#testing--verification)
- [Academic Integrity & Attribution](#academic-integrity--attribution)
- [License](#license)
- [Author](#author)

---

## Overview

This repository contains the complete submission for **COMP2312 Programming III Coursework I**, completed at the **University of Southampton Malaysia** during Semester 1, 2026/2027. The coursework is an **individual assignment** weighted at **10% of the module mark**, adapted from original coursework sheets by Dr. Julian Rathke and Dr. Nick Gibbins at the University of Southampton, UK.

The assignment assesses the ability to **conceptualise programs in functional style**, specifically within the constraints of the **Haskell standard Prelude**. Two cryptographically motivated assessments are implemented:

1. **A1 — Vigenère Cipher**: A pair of encryption and decryption functions with disciplined input normalisation.
2. **A2 — Frequency Analysis**: A generalised frequency-distribution builder for ciphertext partitioned by key length, forming the foundation of classical polyalphabetic cryptanalysis.

Together, these exercises demonstrate functional decomposition, recursive list processing, algebraic data manipulation, and careful attention to edge cases — all without relying on external libraries beyond `Data.Char`.

---

## Coursework Specifications at a Glance

| Attribute | Detail |
|---|---|
| **Module** | COMP2312 Programming III |
| **Institution** | University of Southampton Malaysia |
| **Module Leader** | Dr. Muhammad Imran Babar |
| **Assessment Type** | Individual Coursework |
| **Weighting** | 10% of module mark |
| **Total Marks** | 50 (scaled to 100 on Blackboard) |
| **Effort Estimate** | 10–15 hours |
| **Deadline** | 24 November 2026, 5:00 PM (Malaysia Time) |
| **Submission Method** | Blackboard (`.hs` source + `.pdf`/`.docx` report) |
| **Learning Outcome** | Knowledge and conceptualisation of programs in functional style (A3, PLO6) |

The brief explicitly states that repeated submissions before the deadline are permitted, and feedback is generated against a test suite. Marks are assigned only to the final submission.

---

## Repository Structure

```
COMP2312_Coursework_I/
│
├── Coursework1_QiLiu_36557854.hs      # Complete Haskell source (A1 + A2)
├── COMP2312_Coursework_1.pdf          # Official coursework brief & assessment sheet
├── Qi_Liu_36557854_Coursework1.pdf    # Submitted report (explanation, code, output)
├── LICENSE                             # MIT License
└── .gitattributes
```

| File | Purpose |
|---|---|
| `Coursework1_QiLiu_36557854.hs` | Single-file Haskell submission containing `vigenere` and `frequency`, along with normalisation helpers and recursive workers. |
| `COMP2312_Coursework_1.pdf` | The specification document, including assessment descriptions, marking criteria, and submission requirements. |
| `Qi_Liu_36557854_Coursework1.pdf` | The student report: annotated source code, output screenshots, and test logs demonstrating functional correctness. |

---

## Prerequisites

- **GHC** (Glasgow Haskell Compiler) ≥ 9.0, or **GHCup** for toolchain management.
- **GHCi** for interactive evaluation (recommended for testing).
- Optionally, **Stack** or **Cabal** for project scaffolding, though the submission is a single `.hs` file and compiles with plain GHC.
- No external Haskell packages are required — the implementation uses only the **standard Prelude** and `Data.Char` for character-level utilities where necessary.

> **Important**: The coursework brief restricts solutions to the standard Prelude unless otherwise stated. All functions in this repository respect that constraint. Where `Data.Char` is used (`ord`, `chr`), it is part of the `base` package and does not constitute an external dependency.

---

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/LQ67-67/COMP2312_Coursework_I.git
cd COMP2312_Coursework_I
```

### 2. Load the source into GHCi

```bash
ghci Coursework1_QiLiu_36557854.hs
```

Upon successful loading, the GHCi prompt will display:

```
*Main> 
```

You can now call `vigenere` and `frequency` directly.

### 3. Compile (optional)

If you wish to compile the module as a standalone binary (the source does not include a `main` function, so compilation produces an object file):

```bash
ghc -c Coursework1_QiLiu_36557854.hs
```

---

## Usage

### Vigenère Cipher (A1)

The `vigenere` function takes a key and returns a pair of functions — one for encryption and one for decryption.

```haskell
ghci> let (encrypt, decrypt) = vigenere "LEMON"
ghci> encrypt "ATTACK AT DAWN"
"LXFOPVEFRNHR"
ghci> decrypt "LXFOPVEFRNHR"
"ATTACKATDAWN"
```

The implementation performs **aggressive normalisation** on both the key and the plaintext/ciphertext:

- All lowercase letters are converted to uppercase.
- All non-alphabetic characters and whitespace are removed.
- The key is cleaned **once** at construction time; if the cleaned key is empty, the identity-like behaviour of cleaning the input and returning it unchanged is adopted.

This behaviour is illustrated in the submitted report:

```haskell
ghci> let (enc, dec) = vigenere "LEMON"
ghci> enc "attack, at dawn!"
"LXFOPVEFRNHR"
ghci> dec "lxf op, vef rnhr!"
"ATTACKATDAWN"
```

The report also verifies empty-key edge cases:

```haskell
ghci> let (encEmpty, decEmpty) = vigenere ""
ghci> encEmpty "Hello, World!"
"HELLOWORLD"
```

### Frequency Analysis (A2)

The `frequency` function takes an integer `n` (key length) and a ciphertext `ct`, and returns `n` frequency lists — one for each “column” of the ciphertext under the assumption of an `n`-length key.

```haskell
ghci> frequency 3 "ABCDABCDABCD"
[[('A',3),('D',3)], [('B',3)], [('C',3)]]
```

**Specification semantics**:

- The first frequency list corresponds to the 1st, (n+1)th, (2n+1)th, … characters.
- The second list corresponds to the 2nd, (n+2)th, (2n+2)th, … characters, and so on.
- Only characters that appear at least once are included.
- Each frequency list is sorted in **decreasing order of frequency**.
- Ties are resolved in a stable manner consistent with the specification (typically by first occurrence or character order, depending on the exact requirement in the brief).

This function is a direct implementation of the **Kasiski examination / Friedman test** pre-processing step: by splitting a Vigenère ciphertext into `n` interleaved streams, each stream becomes a simple Caesar cipher, and frequency analysis becomes viable.

---

## Assessment A1 — Vigenère Cipher

### Specification Summary

The `vigenere` function has the following type signature:

```haskell
vigenere :: String -> (String -> String, String -> String)
```

Given a `key`, it returns `(encrypt, decrypt)`, where both functions accept a `String` and return a `String`.

**Marking criteria (10 marks total)**:

| Criterion | Marks |
|---|---|
| Correctness of Encryption Function | 4 |
| Correctness of Decryption Function | 4 |
| Code Quality and Structure | 2 |

### Implementation Approach

The submitted implementation decomposes the problem into clearly separated concerns:

1. **Character predicates and case conversion** (`isAlphaChar`, `toUpperChar`): Restricted to ASCII A–Z / a–z to avoid Unicode-aware behaviour that would break modular arithmetic.
2. **Normalisation** (`cleanString`): Strips non-alphabetic characters and uppercases the remainder.
3. **Key-cycle management** (`encryptRecursive` / `decryptRecursive`): When the key stream is exhausted, it restarts from the original cleaned key.
4. **Modular arithmetic**: Encryption computes `(plain + shift) mod 26`; decryption computes `(cipher − shift + 26) mod 26` to avoid negative results under Haskell’s `mod`.

A notable design decision documented in the report is the use of **ASCII-specific predicates** rather than `Data.Char.isAlpha` / `toUpper`:

> “Data.Char’s isAlpha/toUpper are unicode-aware and would let non A-Z letters through, which breaks the arithmetic below.”

This is a deliberate correctness-oriented choice for a cryptarithmetic domain.

---

## Assessment A2 — Frequency Analysis

### Specification Summary

```haskell
frequency :: Int -> String -> [[(Char, Int)]]
```

Given an integer `n` and a ciphertext `ct`, `frequency n ct` returns a list of `n` frequency lists. Each inner list contains `(Char, Int)` pairs for characters appearing at least once, sorted by **decreasing frequency**.

### Implementation Approach

The implementation builds upon the normalisation discipline established in A1. Characters are partitioned into `n` residue classes by their position modulo `n`, and each class is independently counted and sorted. The result is a list of length `n` (or fewer if some residue classes contain no characters, depending on specification interpretation), with each component satisfying the frequency-ordering invariant.

This function is **key-length-aware**: it does not attempt to guess `n`, but rather provides the analytical primitive that a cryptanalyst would use once `n` is known or estimated. It is therefore a complementary tool to the Vigenère implementation: A1 constructs polyalphabetic ciphertext; A2 prepares the ground for breaking it.

---

## Design Decisions & Implementation Notes

### 1. Standard Prelude Only, with a Single Exception

The coursework brief emphasises that solutions should use the standard Prelude unless otherwise stated. The implementation adheres to this, with `Data.Char` (`ord`, `chr`) used only for character-code conversion — both functions are part of the `base` package and do not introduce external dependencies.

### 2. Eager Normalisation at Key-Construction Time

The cleaned key is computed **once** when `vigenere` is partially applied. This avoids redundant recomputation on every encryption or decryption call and makes the empty-key fallback behaviour explicit and predictable.

### 3. ASCII-Restricted Character Handling

Rather than relying on Unicode-aware predicates, the implementation defines its own ASCII predicates. This is not a limitation but a **domain-appropriate constraint**: the Vigenère cipher operates on the 26-letter Latin alphabet, and extending it to Unicode would require a different algebraic structure.

### 4. Recursive Key Cycling

Both encryption and decryption use two-level recursion: one level over the text, and an inner restart mechanism for the key. This produces a clean, pattern-match-driven implementation that avoids explicit state or `zipWith` gymnastics, aligning with the functional style emphasised in the module.

### 5. Separation of Concerns in A2

`frequency` does not import or depend on `vigenere`. The two assessments are independent at the function level, but conceptually linked through the Vigenère cryptosystem. This modularity improves testability and code quality, which is explicitly rewarded in the marking criteria.

---

## Testing & Verification

The submitted report (`Qi_Liu_36557854_Coursework1.pdf`) contains GHCi transcripts that serve as executable specifications:

| Test | Input | Expected Output |
|---|---|---|
| Classic Vigenère encryption | `enc “ATTACK AT DAWN”` with key `“LEMON”` | `“LXFOPVEFRNHR”` |
| Classic Vigenère decryption | `dec “LXFOPVEFRNHR”` with key `“LEMON”` | `“ATTACKATDAWN”` |
| Round-trip | `dec (enc “ATTACK AT DAWN”)` | `“ATTACKATDAWN”` |
| Normalisation on encryption | `enc “attack, at dawn!”` | `“LXFOPVEFRNHR”` |
| Normalisation on decryption | `dec “lxf op, vef rnhr!”` | `“ATTACKATDAWN”` |
| Empty key | `vigenere “”` then `enc “Hello, World!”` | `“HELLOWORLD”` |

To re-run these tests, load the source into GHCi and paste the expressions above. The report PDF includes screenshots of the original interactive session for verification against the submitted binary.

---

## Academic Integrity & Attribution

This repository is a **personal coursework submission**. The coursework brief permits reference to external materials with proper acknowledgement, and the submission report documents any such use. The implementation itself is original work by **Qi Liu (Student ID: 36557854)**.

If you are a student taking COMP2312 or an equivalent module, **do not copy this code**. Use it as a reference for understanding functional decomposition and Haskell list processing, but produce your own solutions. The University of Southampton’s academic integrity policies apply to all assessed work.

The coursework brief is adapted from materials by **Dr. Julian Rathke** and **Dr. Nick Gibbins** (University of Southampton, UK). The Vigenère cipher specification references the corresponding Wikipedia article, as stated in the brief.

---

## License

This repository is released under the **MIT License**. See the `LICENSE` file for the full text.

You are free to:

- **Use** the code for learning and reference.
- **Modify** and **distribute** it with attribution.
- **Use it commercially** with attribution.

The code is provided **“as is”**, without warranty of any kind, express or implied, including but not limited to the warranties of merchantability, fitness for a particular purpose, and noninfringement.
