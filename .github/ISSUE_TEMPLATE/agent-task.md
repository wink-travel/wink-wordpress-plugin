---
name: Task (agent-friendly)
about: A single, well-specified change that a human or an automation agent can pick up without guessing
title: "<type>(<scope>): <one-line summary>"
labels: []
---

<!--
One concern per issue. Epics and audits get declined by automation.
Add the `agent-ready` label only once every section below is filled in, and never together with `Needs triage`.
This repo's constraints are listed below; an agent will follow them, so please read them too.
-->

**Where:** File path(s) or module, e.g. `src/...`

**Problem / goal:**
What is wrong, missing or wanted, and why. Quote the current text, error or behaviour.

**Change wanted:**
The specific outcome. If there are two reasonable interpretations, say which one you mean.

**Source of truth:**
The Wink web components docs, the plugin README, and WordPress developer documentation.
<!-- Required for anything about product behaviour, pricing, availability, legal terms or API contracts. Link the spec, schema, doc or file. -->

**Done when:**
- [ ] <specific, checkable outcome>
- [ ] No unrelated files changed

**Stack:** PHP WordPress plugin (Composer, PHPCS config, wp-env, WordPress.org distribution). Supports Gutenberg, Avada, Elementor, WPBakery.

**Verify with:**
- PHPCS (`phpcs.xml.dist`) and the plugin tests; `wp-env` for a local site

**Constraints for this repository:**
- Respect WordPress coding standards and WordPress.org plugin rules (escaping, nonces, capability checks).
- The changelog is generated (`cliff.toml`): do not hand-edit CHANGELOG.md.
- Page-builder support differs per builder: name the builder in the issue.
- Do not run release or distribution scripts.
- Never commit credentials, API keys, client secrets, tokens or `.env` files.

**Out of scope:** hosting, deploy, CI and release configuration, and anything the constraints above rule out.
