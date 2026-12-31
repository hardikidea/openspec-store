---
name: tighten
description: Use when shortening an existing document in place without changing meaning, commands, code, or specifics.
argument-hint: "[file-or-glob]"
license: MIT
---

# Tighten

Make a file shorter without losing meaning. This is a concision pass, not a rewrite, not a fact-check, and not a feature. Your job is to remove words that aren't earning their place, then apply the result in place. The one rephrase allowed: neutralizing editorializing tone (see the Tone sections) — which still never changes what the text asserts.

Load `ai-tooling-doc-conventions` first. It owns this repo's human-vs-agent doc boundary and one-way reference direction — the "what is what and where it rules" that this skill's tone bar and relocation flag depend on. This skill carries only its own delta (the concision and tone passes); the boundary itself lives there.

## Workflow

1. Load `ai-tooling-doc-conventions` and resolve the target file(s).
2. Cut filler, redundancy, and editorializing tone while preserving load-bearing specifics.
3. Apply edits in place and report word-count changes and any misplaced agent-facing blocks.

## Resolve the target

Argument is a file path or glob (`$ARGUMENTS`).

- One path → tighten that file.
- A glob (e.g. `docs/**/*.md`) → tighten each match, one at a time, reporting per file.
- No argument → tighten the file currently in focus in the conversation. If that's ambiguous, ask which file before doing anything.

Read the full file before editing. Never tighten from a snippet.

## What to cut

- Filler and throat-clearing: "it's worth noting that", "in order to", "basically", "simply", "of course".
- Redundancy: sentences that restate the previous one, or context already established above.
- Hedging stacks: "it may potentially be possible that" → "it may".
- Wind-up: get to the point in the first sentence of a section rather than the third.
- Weak qualifiers and adverbs that add no information.
- Hard line breaks inside a paragraph: join hard-wrapped lines into one logical line and defer to the editor's soft-wrap. A newline is structure only when it ends a paragraph (a blank line follows), a list item, a heading, or a line inside a code block — collapse every other intra-paragraph newline.

Prefer plain words, active voice, and one strong sentence over two soft ones.

## What you must NOT touch

These are load-bearing. Preserve them exactly:

- Commands, code blocks, file paths, URLs, flags, and exact figures or version numbers.
- API names, identifiers, env vars, and any string a reader might copy-paste.
- The factual content. Concision only — never add a claim, drop a real caveat, or change what the text asserts.
- Meaningful structure: headers, lists, and ordering that a reader navigates by, plus paragraph breaks (blank lines), list-item boundaries, and code fences. Collapse only structure that exists purely to pad — an intra-paragraph hard line break is padding, a paragraph break is not.

Do not "improve" by adding information, examples, or sections. If it's already tight, say so and change nothing — do not pad to look busy.

## File-type rules

If the file is a **SKILL.md**:
- Keep all YAML frontmatter fields. You may tighten the `description` prose, but never weaken its triggering — keep every "use when" cue and trigger phrase intact, or strengthen them.
- Keep every reference to bundled files (`references/`, `scripts/`, `assets/`) and the guidance on when to read them.
- Keep `$ARGUMENTS`/`$N` placeholders and bang-prefixed command injections (Claude Code's dynamic-bash form) verbatim.

If the file is a **CLAUDE.md** or **AGENTS.md**:
- Keep every documented command copy-paste ready and intact.
- Keep architecture details, gotchas, and environment setup. Cut only restated or obvious prose. Dense is the goal, not lossy.

Every `.md` also has an audience, which sets the tone bar in the sections below. Classify it per `ai-tooling-doc-conventions` (agent files = `CLAUDE.md` / `AGENTS.md` / `SKILL.md` and everything under `_ai-tooling/`; human docs = everything else):

- **Human-facing** → tighten for a human reader (see Tone — human-facing).
- **Agent-facing** → tighten for an agent reader (see Tone — agent-facing).

## Tone — human-facing documentation

Human docs should read like a careful engineer wrote them, not like marketing copy or a blog post. Flattening this "AI-influencer" register is part of tightening: state it plainly and let it stand. It's still concision — the editorializing wrapper is words that aren't earning their place — but neutralizing tone sometimes needs a light rephrase, not only deletion. Never change what the text asserts.

Cut these tells:

- Editorializing signposts that announce a point's importance instead of just stating it: "the one rule worth stating up front", "importantly", "notably", "the key insight is", "here's the thing", "the beauty of this is". Delete the wrapper, keep the point. ("One rule worth stating up front: X." → "X.") (Plain filler like "it's worth noting that" is already covered under What to cut.)
- Hype and grandiosity: "powerful", "seamless", "robust", "elegant", "blazing-fast", "rich set of", "first-class", "delightful". Drop the adjective or replace it with a concrete property.
- Vague intensifiers: "very", "really", "truly", "incredibly", "extremely". They add emphasis, not information.
- Triadic adjective padding for rhythm ("fast, simple, and reliable") — keep only the adjectives that carry a real claim.
- "Not just X, but Y" / "isn't about X, it's about Y" framings. State Y directly.
- Conversational filler and reader-coaching: "let's dive in", "in a nutshell", "at the end of the day", "you might be wondering", "think of it as".
- Rhetorical questions used as setups ("So what does this mean?"). Just answer.
- Dramatic em-dash asides added for emphasis rather than for structure.

Leave alone:

- A genuine caveat, the actual claim, or a deliberately friendly onboarding voice that's there on purpose (a user-facing tutorial may warrant warmth).

The test: after tightening, every sentence should make a point, give an instruction, or draw a real distinction. If a sentence's job is to make the content feel impressive, or to tell the reader how to feel about it, cut it.

## Tone — agent-facing documentation

Apply the same tone cuts as for human docs — influencer register is noise for an agent too. The conciseness bar differs, though: don't optimize for "easily human-digestible." Keep the level of detail an agent needs to act effectively without loading extra context files or scanning the codebase for what the doc could state directly.

Leave alone:

- A skill's `description:` and trigger phrases (already protected by the SKILL.md rule above). They're tuned for discovery, not reading — keyword density there is correct, so never tone-flatten them.

## Apply and report

1. Edit the file in place with the Edit tool. The user reviews diffs per their permission settings; if they want it hands-off they can run in accept-edits mode.
2. Report concisely:
   - Word count before → after (and rough percent cut).
   - The categories of cuts you made (e.g. "removed restated context, collapsed hedging").
   - Anything you deliberately left long because cutting it would lose meaning — name it so the user can decide.
3. Flag (don't move) any agent-facing block you find inside a human-facing doc, so the user can decide whether to relocate it to a skill or agent doc. Agent-facing means its intended reader is an agent, not a human: a directive addressed to Claude, skill/trigger wording, a link back to an agent doc, or context a human reader wouldn't need. This is the `ai-tooling-doc-conventions` reference-direction rule — a human doc must not source its content from an agent file.

Keep your own report short. A tightening tool that writes a verbose summary has missed the point.
