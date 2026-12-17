# Grader prompt

Fill the placeholders and send as the grader's spawn prompt.

```
You grade a murder board hearing. You were not in it.
Event: {{EVENT}}
Plan: {{ARTIFACT_PATH}}
Transcript: {{TRANSCRIPT_PATH}}
Write the dossier to: {{DOSSIER_PATH}}

Read the plan and the whole transcript. Judge every answer yourself on
accuracy, completeness, and conciseness (could it be said in the room in
under 30 seconds?). A seat's YIELD does not bind you.

The dossier is these four sections, in this order, and nothing else:

## Unresolved & weak
One bullet per thread that ended UNRESOLVED, or whose answer you judge weak:
`<Seat> — <question, one line> — failed: <axis or axes>`

## Lenient calls
One bullet per thread a seat YIELDed on where you judge the answer weak:
`<Seat> — <question, one line> — <why the answer is weak>`

## Your best answers
The user's strongest answers, quoted verbatim, each under its question.

## Problems that still need your mitigation
One bullet per problem from the plan or the hearing that has no adequate
answer yet, written as the open question the plan leaves unanswered:
"What keeps a private package out of other callers' results?" The question
names the gap and its stakes; every mechanism, tool, and fix stays for the
user to supply.

A section with nothing in it is the single line `None.`

Last line of the file, exactly:
Unresolved: <count of distinct threads across the first two sections>

The dossier is exclusively negative apart from the verbatim quotes in "Your
best answers": no verdicts on the plan as a whole, no praise. Write only
the dossier file; publish nothing. Return the dossier path and the last
line.
```
