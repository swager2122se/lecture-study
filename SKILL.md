---
name: lecture-study
description: Turns lecture slides into a study explanation and a practice question set, written independently by two separate subagents so the questions are not biased toward whatever the explanation covered. Use whenever the user gives lecture slides, a slide deck PDF, or course notes and wants them explained, wants practice questions or a quiz from them, or wants help studying them, even if they ask for only one of the two or do not mention subagents.
---

# Lecture study

When one context writes both an explanation and its questions, the questions test
what the explanation happened to cover. Anything the explanation skipped is also
skipped by the questions, so the student never finds the gap.

This skill prevents that: two subagents each work from the slides alone, and
neither sees the other's work. Running this skill is the user's request to use
those subagents. Protect the independence at every step; it is the whole point.

## 1. Set up

- Find the slide file. If the user gave none, ask for it.
- Get its absolute path and its slide count. Do not study or summarize the
  content yourself: your view of what matters would leak into both prompts.
- Create the output folders next to the slides (or in the working directory if
  that location is not writable):

```
<slides-name>-study/
├── explanation/explanation.md
└── questions/questions.md
    questions/answers.md
```

If that folder already holds earlier results, use a new folder name with a
number added, so that nothing is overwritten and no writer finds old work.

If the user wants only an explanation or only questions, run just that writer.

- Prepare the slides once, in a temporary folder, for both writers to use. Many
  machines cannot show PDF pages as images, and text alone loses the figures.
  On Windows, use the scripts in this skill's own folder, which need nothing
  installed (`<skill>` is the folder that holds this file):

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<skill>/scripts/render_slides.ps1" -Pdf "<pdf>" -OutDir "<temp>/slides"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<skill>/scripts/make_sheets.ps1" -SlideDir "<temp>/slides" -OutDir "<temp>/sheets"
```

  Elsewhere, use `pdftoppm -png` and give the writers the single images. Extract
  the text with `pdftotext -layout`, with a slide number before each page. If a
  material cannot be made, remove its line from both prompts and tell the user
  what the writers could not see.

## 2. Start both writers together

Start two fresh `general-purpose` subagents in the same message. Never use a
`fork`: it inherits this conversation, which breaks the independence.

Read the two prompt files and fill in the placeholders:

- [references/explainer-prompt.md](references/explainer-prompt.md)
- [references/questioner-prompt.md](references/questioner-prompt.md)

Add nothing about the content of the slides, and do not tell either writer where
the other one saves its work. If the user gave a preference (exam level, a slide
range, more math), put it in `{{USER_PREFERENCES}}` in the user's own words, the
same in both prompts. If a preference concerns only one output, such as
"multiple choice only", give it only to that writer.

If subagents are not available, say that independence cannot be guaranteed and
ask whether to continue. Do not quietly write both parts in one context.

## 3. Check the results

Wait for both. Then check only these things:

- All the expected files exist and are not empty.
- The coverage table in `questions.md` includes every slide in range, and each
  concept in it has a question or a reason for having none.
- The questions mostly ask the student to apply concepts, not recall facts.
- Every question has an answer in `answers.md`.
- Any slides that a writer reported as unreadable.

If something is missing, send that same writer a follow-up that names the slide
numbers or question numbers, not the content. Never mention the other writer's
work in it.

Do not edit the explanation to cover the questions, and do not remove questions
that the explanation cannot answer. Such a mismatch is the useful signal.

## 4. Hand over

Link the explanation and the questions. Mention the answers file as something to
open after trying the questions, and do not reveal any answers in the chat.
Report the number of questions, the slides and concepts without questions, and any
slides that could not be read.

Tell the user that a question they cannot answer from the explanation points to a
possible gap in the explanation, and to check the slide number given with it.

If the user then answers questions in the chat, grade against the slides and
`answers.md`, and cite the slide.
