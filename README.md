# lecture-study

A Claude Code skill that turns lecture slides into an explanation and a set of
practice questions, each written by a separate subagent.

## Why two subagents

When one chat writes both, the questions only test what the explanation already
covered. If the explanation skips a topic, the questions skip it too, and you
never notice. Here each subagent works from the slides alone, so a question you
cannot answer from the explanation points to a possible gap in it.

## What you get

- `explanation.md`: follows the lecture, with small examples for major and hard concepts
- `questions.md`: questions that make you apply the concepts, with a table showing
  which question covers which concept
- `answers.md`: worked answers with slide numbers, kept separate so you can try first

## Install

Clone it into your personal skills folder.

Windows (PowerShell):

```powershell
git clone https://github.com/swager2122se/lecture-study "$HOME\.claude\skills\lecture-study"
```

macOS or Linux:

```bash
git clone https://github.com/swager2122se/lecture-study ~/.claude/skills/lecture-study
```

## Use

Start a new Claude Code session, attach a lecture PDF, and type `/lecture-study`.
You can add preferences, such as "only slides 20 to 60" or "exam level".

## Requirements

- Claude Code, since the skill needs subagents
- `pdftotext`, to extract the slide text (it comes with Git for Windows)
- Windows 10 or 11: nothing else, the slide images are made with the built-in PDF renderer
- macOS or Linux: `pdftoppm`, from poppler. Not tested yet.
