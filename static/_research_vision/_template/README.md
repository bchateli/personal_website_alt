# Chalmers Quarto/reveal.js template

Quarto version of `chalmers_updated_beamer/`: the same layout, measured to within about 1 px on a 1920×1080 canvas.

```
slides.qmd                the deck (copy this folder to start a new one)
refs.bib
figs/                     your figures and videos
_quarto.yml               loads the theme (\usepackage{_template/theme})
_template/
  README.md               this file
  tex2mathjax.py          regenerates assets/macros.js from macros.tex
  quarto/                 read by Quarto when rendering
    chalmers.yml            reveal.js options; the entry point _quarto.yml loads
    theme.scss              layout, colours, boxes, footer
    header.html             fonts, MathJax config, scripts
    title-slide.html        purple title slide
    chalmers.lua            section slides, pop-ups, \slidecite, last slide
    slidecite.csl           citation format for \slidecite
  assets/                 loaded by the browser while presenting
    chalmers.js             per-slide footer (number, short title, wordmark)
    macros.js               MathJax macros (generated: do not edit)
    mathjax/                MathJax 3.2.2, bundled for offline use
    fonts/                  Source Sans Pro
    figures/                official Chalmers wordmarks and emblem
```

After changing the Beamer `macros.tex`: `python3 _template/tex2mathjax.py`.

Build with `quarto preview slides.qmd` (live reload) or `quarto render slides.qmd`.
To present on another computer, copy the whole folder and open `slides.html`.

Slides are 1920 px wide; the height follows the screen (1080 on 16:9, 1200 on 16:10, 1440 on 4:3),
so the slide always fills a fullscreen window (`F`). Content is anchored to the top, the footer to
the bottom, title and closing slides to the middle. Design on 16:9: whatever fits there fits everywhere.
PDF export (`?print-pdf`) stays 1920×1080.

## Beamer → Quarto

| Beamer | Quarto |
|---|---|
| `\begin{frame}{Title}` | `## Title` |
| `\heading{Section}` | `# Section` |
| `\pause` | `. . .` |
| `\onslide<2->{...}` | `::: {.fragment}` … `:::` (or `[text]{.fragment}`) |
| `\only<2>` | `::: {.fragment .fade-in-then-out}` |
| `\alr{x}` `\alg` `\alb` `\al` | `[x]{.alr}` `.alg` `.alb` `.al` |
| `\alr<2>{x}` | `[x]{.fragment .to-alr}` (also `.to-alg`, `.to-alb`, `.to-al`) |
| `\textbf` / `\bseries` | `**x**` (semibold) / `[x]{.bold}` |
| `columns` | `:::: columns` / `::: {.column width="40%"}` |
| `\begin{bluebox}[Title]` | `::: bluebox` + `### Title` as first line (also `redbox`, `purplebox`, `block`) |
| `clearcallout` / `cleartext` | `::: clearbox` / `::: takehome` |
| `\popup<2>[Title][redcallout]{...}` | `::: {.popup .fragment .redcallout}` + `### Title` (put it last in the slide) |
| `\slidecite{a,b}` | `[@a; @b]{.slidecite}` |
| `\lastslide[msg]` | automatic; `last-slide: "msg"` or `false` in the YAML |
| `\contact{...}`, `\author` | `contact:`, `author:` (and `short-author:`) in the YAML |
| `\insertshorttitle` | `short-title:` in the YAML |
| `[noframenumbering]` | `## Title {visibility="uncounted"}` (no number, no footer); `{.no-footer}` hides only the footer |
| video | `![](videos/x.mp4){autoplay loop}` or `{background-video="videos/x.mp4"}` on the slide |

Maths is LaTeX inside `$…$` / `$$…$$`, with every macro from `macros.tex`.
`\begin{align}` inside `$$` is numbered like LaTeX; `\label`/`\eqref` work.
