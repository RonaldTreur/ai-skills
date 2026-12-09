# Writing

Write so a tired engineer understands on the first read.

## Pick the mode first

For a README, guide or design doc: one document, one mode. Does the content inform doing or understanding, and does it serve learning or work?

- **Tutorial** (doing, learning). Say what the reader will build; every step shows a visible result.
- **How-to** (doing, work). Steps to a goal a person has, named by the task; no background.
- **Reference** (understanding, work). Facts for lookup, dry and complete, structured like the thing described.
- **Explanation** (understanding, learning). One bounded topic, the why, with context and trade-offs. Opinion is allowed here only.

Split and link instead of mixing modes.

## Sentences

- Talk to the reader as "you", in the present tense. Say who does what. Use the passive only when the actor is unknown.
- One instruction per sentence, and one thought per sentence elsewhere. Split an instruction past about 20 words.
- Put the condition or warning before the step it guards.
- Keep "the", "a" and "that". Dropped small words read two ways.
- One word per action and one name per thing, everywhere. Use the real symbol, file, flag or command name.
- Make every "it" and "this" point at one obvious thing; repeat the noun when in doubt.
- Be specific: "a column rename fails the build", not "schema changes can cause issues".
- When a rule makes a sentence worse, fix the sentence another way.

## Cut these

- Filler and hedging: "in order to", "it is important to note", "could potentially".
- Inflated words: "utilize", "leverage", "facilitate", "crucial", "robust", "seamless", and "serves as" for "is".
- "Not just X, but Y", forced groups of three, and synonym cycling for one thing.
- Em dashes, a colon as a mid-sentence connector, bold on every term, and a bold label that only restates its line.
- A generic conclusion or a closing offer.
- Abstract metaphor nouns where a plain word exists ("surface", "substrate", "north star"), and any sentence that could appear unchanged in another project's docs.
- Arrows and symbol shorthand that make the reader decode.
- "Simply", "easy" and "quickly" in a procedure.
