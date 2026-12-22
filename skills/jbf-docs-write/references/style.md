# Style

Used when the project has no style guide. The target is **plain**: a reader gets each sentence on the first pass.

## Structure

- **Lead with the point.** The first sentence of the document, each section and each paragraph says what it's about or what to do. Background follows.
- **Headings say something.** "Retries stop after three attempts" beats "Retry behaviour" in explanations; task headings start with a verb ("Rotate the key").
- **One idea per paragraph,** three or four sentences at most.
- **Lists for steps and parallel items; tables for things compared across the same attributes; prose for reasoning.**
- **Numbered lists only when order matters.**
- **Code, commands, paths, names and values in code formatting,** exactly as typed.

## Sentences

- Short and active: "The job retries the request", not "The request is retried by the job".
- Address the reader as "you" in guides and runbooks; use "we" for the team's decisions.
- Concrete over abstract: name the file, the number, the command.
- One term per idea. Once it's "workspace", it's never "project" or "space" for the same thing. Define a term the first time it appears, or link to its definition.
- Spell out an acronym the first time, unless every reader uses it daily.
- Present tense for how things work; future only for things that haven't happened.

## Cut

- Openers that announce rather than say ("This document describes…", "In this section we will…").
- Hedges and intensifiers that carry nothing: "simply", "just", "very", "basically", "easily", "of course".
- Restating the heading in the first sentence.
- Marketing tone: "powerful", "seamless", "robust", "best-in-class".
- Summaries of what the reader just read, except a document's opening summary.

## Examples

- Real values from the project, not `foo` and `bar`.
- Short, runnable, and showing the output when the output is the point.
- Placeholders in a consistent form (`<your-region>`), with how to find the value.

## Accessibility and reach

- Every image has alt text that says what it shows; diagrams also get a sentence that states their point.
- Link text says where it goes ("the deploy guide"), never "here".
- Avoid idioms and culture-specific references for readers in other languages.
