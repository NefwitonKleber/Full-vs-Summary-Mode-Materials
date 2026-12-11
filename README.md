# Full vs Summary Mode Materials

A LaTeX document class for producing **full** and **summary** versions
of materials for the "Real Analysis Study Group of Cariri", an extension
project at Federal University of Cariri (UFCA).

The class is designed around a single source document. The `full` mode
preserves the usual document content, while the `summary` mode filters
content according to the environments and commands provided by the
class.

## 1. Requirements

The class depends on the following LaTeX packages:

-   `geometry`
-   `setspace`
-   `needspace`
-   `enumitem`
-   `amsthm`
-   `amsmath`
-   `amssymb`
-   `mathtools`
-   `environ`
-   `expl3`
-   `tcolorbox`
-   `fancyhdr`
-   `hyperref`
-   `nomencl`
-   `booktabs`
-   `fontenc`
-   `inputenc`
-   `babel`

These packages must be available in the LaTeX distribution used to
compile the document.

Place `fsmmaterials.cls` in the project directory, or install it in a
directory searched by LaTeX.


## 2. Selecting the document mode

Select the mode through the class option:

``` latex
\documentclass[full]{fsmmaterials}
```

or:

``` latex
\documentclass[summary]{fsmmaterials}
```

The difference is presented in table:

| Option | Behaviour |
|:------:|:---------:|
| `full` | Includes the document content normally. |
| `summary` | Filters content according to the class rules. |
  
> If no option is supplied, the class starts in full mode.


## 3. Basic project structure

A project can be organized into a main file and separate content files:

``` text
project/
├── main.tex
├── fsmmaterials.cls
├── shortcuts.tex
├── content/
│   ├── real-numbers.tex
│   └── sequences.tex
└── references.bib
```

A minimal `main.tex`:

``` latex
\documentclass[summary]{fsmmaterials}

\begin{document}
    \fsmmprintcover
        {Sequence of Real Numbers}
        {November 2026}

    \fsmminput{content/real-numbers}
    \fsmminput{content/sequences}

    \fsmmprintallreferences{references}
\end{document}
```

Use `\input` for preamble files such as `shortcuts.tex`. Use
`\fsmminput` for content files that should be processed by the summary
engine.

## 4. Content inclusion rules

In summary mode, the class applies the following rules:

| Content | Summary Mode | Full Mode |
|:--------|-------------:|----------:|
|Ordinary paragraphs | Omitted | Included |
| `theorem` | Included | Included |
| `proposition` | Included | Included |
| `lemma` | Included | Included |
| `corollary` | Included | Included |
| `definition` | Included | Included |
| `axiom` | Included | Included |
| `example` | Omitted by default | Included |
| `remark` | Omitted by default | Included |
| `proof` | Omitted by default | Included |
| `fsmmquestion` | Included | Included |
| `fsmmsolution` | Omitted  | Included |
| `fsmmforceinsummary` body | Included | Included |

The summary engine collects retained content in a buffer and prints it
when `\fsmminput` finishes processing the corresponding file.

### Example content file

``` latex
\section{Real Numbers}

The real numbers form a complete ordered field.

\begin{definition}
A set is bounded above if it has an upper bound.
\end{definition}

\begin{theorem}
Every nonempty subset of the real numbers that is bounded above
has a supremum.
\end{theorem}

\begin{proof}
The proof goes here.
\end{proof}

\begin{example}
This example is omitted from the summary by default.
\end{example}
```

In summary mode, the ordinary paragraph, proof, and example are omitted.
The definition and theorem are retained.

## 5. Explicitly retaining content

Use `fsmmforceinsummary` when a block must appear in both modes,
including its ordinary text and environments that are normally omitted
from the summary.

``` latex
\begin{fsmmforceinsummary}

This explanatory paragraph will appear in the summary.

\begin{example}
This example will also appear in the summary.
\end{example}

\begin{proof}
This proof will appear in the summary.
\end{proof}

\end{fsmmforceinsummary}
```

In full mode, the environment simply outputs its body. In summary mode,
the body is registered as a single block and replayed with summary
filtering disabled.

**Execution note:** in summary mode, the forced block is executed when
the summary buffer is dumped, rather than at the point where the source
block is encountered. Definitions or state changes that must be
available before that point should be placed outside the forced block.


## 6. The `\fsmminput` command

Syntax:

``` latex
\fsmminput{filename}
```

The command behaves differently according to the selected mode:

-   **Full mode:** calls `\input{filename}` directly.
-   **Summary mode:** clears the summary buffer, inputs the file, and
    then prints the collected content.

This means that each `\fsmminput` call creates an independent
collection-and-output cycle. The buffer is cleared at the beginning of
every call.

For example:

``` latex
\fsmminput{content/chapter-one}
\fsmminput{content/chapter-two}
```

Each file is collected and printed separately. Content accumulated by
one call is not retained for the next call.

Do not use ordinary `\input` for a content file when its environments
are expected to be collected and emitted by the summary engine. Use
`\input` for files that should be processed directly, such as preamble
configuration files.

## 7. Sections and headings

The class redefines `\section`, `\subsection`, and `\subsubsection`.

In full mode, headings are printed normally. In summary mode, the
heading commands are processed inside a discarded box, so the headings
are not visibly printed.

The current implementation does not use section boundaries to create
separate summary buffers. Retained environments are collected according
to the `\fsmminput` call that contains them.

## 8. Questions and solutions

The class provides the `fsmmquestion` environment.

Syntax:

``` latex
\begin{fsmmquestion}{Source}{Year}
Question statement.
\end{fsmmquestion}
```

An optional third argument adds an adaptation footnote:

``` latex
\begin{fsmmquestion}{Source}{Year}[Adapted from the original statement.]
Adapted question statement.
\end{fsmmquestion}
```

The question is included in both modes.

Use `fsmmsolution` for the corresponding solution:

``` latex
\begin{fsmmsolution}
The solution goes here.
\end{fsmmsolution}
```

Solutions are included in full mode and omitted in summary mode.

The class also defines `solvedquestion`, whose printed number has the
form `section.question`.

## 9. Cover and bibliography

### Cover

``` latex
\fsmmprintcover{Title}{Date}
```

The cover has different layouts in full and summary modes:

-   Full mode uses a separate title page.
-   Summary mode prints a more compact cover on the current page.

### Bibliography

Print every entry in the `.bib` file:

``` latex
\fsmmprintallreferences{references}
```

This command uses `\nocite{*}`.

Print only cited entries:

``` latex
\fsmmprintusedreferences{references}
```

Both commands use the `ieeetr` bibliography style.

### Nomenclature

``` latex
\fsmmprintnomenclature{nomenclature-file}
```

The command inputs the specified file, prints the nomenclature, and adds
horizontal rules around it. In full mode, it also issues a page break
after the nomenclature.

The class loads `nomencl` and calls `\makenomenclature`. The
nomenclature generation step must also be run as part of the compilation
workflow when entries are used.

## 10. Custom variables

The class provides `\fsmmnewvariable` to create a variable getter and
setter.

Syntax:

``` latex
\fsmmnewvariable{topic}
```

This creates:

-   `\fsmmvartopic` --- retrieves the variable value.
-   `\fsmmsetvartopic{value}` --- assigns a new value.

Without an initial value, the variable is set to `MISSING`.

An initial value can be supplied as an optional argument:

``` latex
\fsmmnewvariable{topic}[Real Analysis]

\fsmmvartopic

\fsmmsetvartopic{Topology}
\fsmmvartopic
```

## 11. Summary buffer commands

The class exposes the following commands for lower-level control:

  --------------------------------------------------------------------------
  Command                                Purpose
  -------------------------------------- -----------------------------------
  `\fsmmclearsummarybuffer`              Clears all collected summary
                                         content.

  `\fsmmregisterenv{begin}{end}{body}`   Registers an environment-like
                                         block.

  `\fsmmregisterusualcontent{body}`      Registers ordinary content.

  `\fsmmdumpsummarybuffer`               Prints the collected content.

  `\fsmmcollectcontentonly{content}`     Typesets content into a discarded box.
  --------------------------------------------------------------------------

These commands are primarily intended for class internals and advanced
extensions. For ordinary content files, prefer `\fsmminput`.

## 12. Compilation

Compile the main `.tex` file with the usual LaTeX workflow for the
bibliography and nomenclature tools used by the project.

For a BibTeX bibliography, a typical sequence is:

``` bash
pdflatex main
bibtex main
makeindex main.nlo -s nomencl.ist -o main.nls
pdflatex main
pdflatex main
```

Adapt the sequence to the compiler and build system in use. If the
document does not use nomenclature, the `makeindex` step may be
unnecessary.

## 13. Current implementation notes

-   The summary buffer is global and is cleared at the start of every
    `\fsmminput` call.
-   Forced content is replayed when the buffer is dumped. Side effects
    inside that block therefore occur at replay time.
-   `example`, `remark`, and `proof` are not retained by default in
    summary mode.
-   The current nested-`fsmmforceinsummary` check relies on
    `\iffsmminternalisonforcecontext`, but the current environment
    implementation does not set that flag. Do not rely on nested-block
    detection until that logic is completed.
-   The class is a project-specific implementation. Test new
    environments and packages in both modes before relying on them in a
    final document.


# LICENSE
This work may be distributed and/or modified under the conditions of
the LaTeX Project Public License, for more info see `LICENSE`.
