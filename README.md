# Danger-Changelog

A plugin for [danger.systems](https://danger.systems) that obsessive-compulsively lints your project’s `CHANGELOG.md`. It can make sure, for example, that changes are attributed properly, have a valid version number, a date in the ISO8601 format, balanced parenthesis and brackets, and that they’re always terminated with a period.

[![Gem Version](https://badge.fury.io/rb/danger-changelog.svg)](https://badge.fury.io/rb/danger-changelog)
[![Build Status](https://github.com/dblock/danger-changelog/actions/workflows/test.yml/badge.svg?branch=master&event=push)](https://github.com/dblock/danger-changelog/actions/workflows/test.yml)

# Table of Contents

- [What’s a correctly formatted CHANGELOG file?](#whats-a-correctly-formatted-changelog-file)
- [Installation](#installation)
- [Usage](#usage)
- [Configuration](#configuration)
  - [changelog.filename](#changelogfilename)
  - [changelog.format](#changelogformat)
  - [changelog.placeholder_line](#changelogplaceholder_line)
  - [changelog.ignore_files](#changelogignore_files)
  - [changelog.strict_semver](#changelogstrict_semver)
  - [changelog.unreleased_labels](#changelogunreleased_labels)
  - [changelog.unreleased_heading](#changelogunreleased_heading)
  - [changelog.only_added](#changelogonly_added)
  - [changelog.check_intent and changelog.intent_words](#changelogcheck_intent-and-changelogintent_words)
  - [changelog.check_links](#changelogcheck_links)
  - [Conditional reminders](#conditional-reminders)
- [Checks](#checks)
  - [changelog.check!](#changelogcheck)
    - [changelog.have_you_updated_changelog?](#changeloghave_you_updated_changelog)
    - [changelog.is_changelog_format_correct?](#changelogis_changelog_format_correct)
- [What Isn’t Checked](#what-isnt-checked)
- [Contributing](#contributing)
- [Copyright](#copyright)

## What's a correctly formatted CHANGELOG file?

By design, `danger-changelog` is quite strict with what it allows as a valid changelog file, using the [Intridea style](doc/intridea.md), [used by this library itself](CHANGELOG.md). It also supports the [Keep a Changelog](doc/keep_a_changelog.md) format.

Intridea PR and author links can be inline links or [Markdown references](doc/intridea.md#changelog-entries), with definitions elsewhere in the file. Undefined references are reported without changing the original entry shown in the report.

Entries can begin with multiple inline issue or pull request links separated by `, ` or `: `, followed by `: ` and the description. A GHSA or CVE [security advisory link](doc/intridea.md#changelog-entries) can be used in place of any of them.

## Installation

Requires Ruby 3.1 or newer. Add `danger-changelog` to your Gemfile.

```
gem 'danger-changelog'
```

Call `changelog.check!` from your `Dangerfile`. Make a pull request and see this plugin in action.

## Usage

Methods and attributes from this plugin are available in your `Dangerfile` under the `changelog` namespace.

## Configuration

Every option can be set globally on `changelog` or passed as a keyword to a check. Per-check keywords override global defaults only for that call; parsing and reports use an immutable snapshot. Unknown options and invalid values raise `ArgumentError`.

```ruby
changelog.ignore_files = ['README.md', /\.txt$/]
changelog.check!
changelog.check!(filename: 'packages/api/CHANGELOG.md')
changelog.check!(filename: 'CHANGES.md', format: :keep_a_changelog)
```

Global strings and arrays are copied and frozen; assign a new value rather than modifying a setting in place. The deprecated `Danger::Changelog.configure` block still sets global defaults.

### changelog.filename

Set the CHANGELOG file name, defaults to `CHANGELOG.md`.

```ruby
changelog.filename = 'CHANGES.md'
changelog.check!(filename: 'CHANGES.md')
```

### changelog.format

Set the format of the CHANGELOG file.

```ruby
changelog.format = :keep_a_changelog
changelog.check!(format: :keep_a_changelog)
```

Available formats are [Intridea](doc/intridea.md) (default) and [Keep a Changelog](doc/keep_a_changelog.md). Symbol and string format names are accepted.

### changelog.placeholder_line

Customize the `* Your contribution here.` line. Set the value to `nil` to stop checking for one.

```ruby
changelog.placeholder_line = "* Your change here.\n"
changelog.check!(placeholder_line: 'Your change here.')
```

The leading `* ` and trailing newline are added when omitted. This option applies to the Intridea parser; Keep a Changelog does not require a placeholder.

### changelog.ignore_files

Ignore additions and changes with a certain name or expression, default is to ignore `README.md` changes.

For example, ignore `UPGRADING.md` and all `.txt` files.

```ruby
changelog.ignore_files = ['README.md', 'UPGRADING.md', /\.txt$/]
changelog.check!(ignore_files: ['README.md', 'UPGRADING.md', /\.txt$/])
```

### changelog.strict_semver

Require three-component Semantic Versions by default. Set `strict_semver: false` to accept numeric versions with two or more components, such as `2.0` or `1.2.3.4`, with optional prerelease/build suffixes. Date, delimiter, and other formatting checks remain active. This applies to both supported formats.

```ruby
changelog.strict_semver = false
changelog.check!(filename: 'CHANGES.md', strict_semver: false)
```

### changelog.unreleased_labels

By default (`nil`), header validation accepts existing label spellings such as `Next`, `next`, `Unreleased`, and project-specific words. Supply a list to replace that permissive behavior with exact, case-sensitive matching in both formats:

```ruby
changelog.unreleased_labels = ['Next']
changelog.check! # Accepts 0.4.0 (Next), rejects 0.4.0 (next).
changelog.is_changelog_format_correct?(unreleased_labels: ['Next', 'Unreleased'])
changelog.check!(unreleased_labels: nil) # Restore permissive validation for this call.
```

The list restricts labels following a version (with or without delimiters) and standalone labels enclosed in parentheses, brackets, or braces, such as `[Unreleased]`. Bare versions, release dates, and ordinary unwrapped titles such as `Changelog` and `Changed:` remain unaffected. Labels are literal strings, not regular expressions; custom labels may contain spaces and punctuation. Each must be nonempty, have no leading/trailing whitespace, and contain no newlines or enclosing delimiter characters. An empty list rejects all labels while still allowing dated and bare versions.

This option validates header spelling, not entry placement. Configure `unreleased_heading` separately if you adopt a custom heading convention; setting the label list does not change its pattern.

### changelog.unreleased_heading

By default, added list entries must belong to an unreleased section. The default heading pattern, `/(?:\(Next\)|\[Unreleased\])/i`, recognizes Intridea's `(Next)` and Keep a Changelog's `[Unreleased]`, case-insensitively. This global or per-check setting applies to both formats and is enforced by `check!` after its existing checks pass:

```ruby
changelog.unreleased_heading = /\(Next\)/
changelog.check!
changelog.check!(format: :keep_a_changelog, unreleased_heading: /\[Unreleased\]/i)
changelog.check!(unreleased_heading: nil) # Allow intentional historical corrections.
```

Only added `*` or `-` list lines in Danger's changelog diff are checked. Nested category headings stay inside the release; the next heading at the same or shallower level ends it. Unchanged historical entries are ignored. Historical corrections appear as additions too; use `unreleased_heading: nil` for those PRs and release-preparation changes. Customize the pattern for your project's heading convention.

Call `changelog.entries_in_unreleased_section?(unreleased_heading: /\(Next\)/)` to run this check separately. Missing diff data produces an explicit error rather than silently skipping the enabled check.

### changelog.only_added

Format validation and enabled intent validation check the entire file by default (`only_added: false`). Set `only_added: true` globally or per check to report line-level format problems and compare intent words only on added lines in Danger's diff. Edited historical entries count as additions. Headers, punctuation, capitalization, attribution, and reference diagnostics follow this scope; reference definitions elsewhere in the file remain available for resolution.

```ruby
changelog.only_added = true
changelog.check!
changelog.is_changelog_format_correct?(only_added: false)
```

Missing files, required placeholders, and Keep a Changelog preamble requirements always apply to the whole file. Missing diff data is an explicit failure when added-only checking is requested for a changed changelog. An unchanged file has no added-line diagnostics but still receives global checks.

Release-section placement always checks additions only, regardless of `only_added`; checking released history against an unreleased section would incorrectly reject existing releases. Use `unreleased_heading: nil` to disable placement validation.

### changelog.check_intent and changelog.intent_words

Opt into a finite dictionary of intent words and consistent wording within each verb family with `check_intent: true`. This rule is disabled by default and works with both formats. Once enabled, it checks the entire file by default, skipping the configured placeholder and fenced code examples. Set `only_added: true` to compare only added entries, excluding unchanged history. Missing diff data is an error only when added-only checking is requested for a changed changelog.

```ruby
changelog.check_intent = true
changelog.check!
changelog.check!(check_intent: true, intent_words: %w[Add Fix Remove])
changelog.intent_correct?(check_intent: true)
```

The default verb families are **Add, Allow, Change, Clarify, Deprecate, Disable, Document, Enable, Fix, Improve, Optimize, Refactor, Remove, Rename, Replace, Revert, Simplify, Support, Update, Upgrade**, including their past, third-person present, and gerund forms (for example, `Add`, `Added`, `Adds`, `Adding`; `Fix`, `Fixed`, `Fixes`, `Fixing`). Any form is acceptable on its own, but mixing forms within a family fails: `Add` with `Added` fails, while repeated `Added` entries pass. Each family is independent, so `Added` with `Fix` passes. Diagnostics ask later entries to match the first form used among the checked entries and include its line number. Unknown words show the allowed dictionary.

`intent_words` replaces the entire dictionary and must be a nonempty array of single words. Custom words are accepted exactly as listed, without automatic inflection; known forms still belong to their built-in verb family for consistency checks. Matching is case-sensitive, supports Unicode letters, and checks the first word after an optional PR reference or inline link. Setting a dictionary alone does not enable the rule. Projects with non-English prose, emoji-first entries, or inline-code-first descriptions should leave it disabled or adopt a compatible custom word list. Existing format validation remains independent; a custom dictionary does not relax capitalization rules.

### changelog.check_links

By default, a link whose text doesn't match its URL is reported, such as `[#17](https://github.com/owner/repo/pull/18)` or `[@antondomashnev](https://github.com/antondmashnev)`. Numbers must match exactly, and author names are compared ignoring case and any `[bot]` suffix. Only the links before the description and the author link are checked. Security advisory links are not compared, because a CVE is often linked to its GHSA page. Nothing is requested over the network, so a matching link to a page that doesn't exist is still accepted.

```ruby
changelog.check_links = false
changelog.check!
changelog.check!(check_links: false)
```

This rule is enabled by default, applies to the Intridea format, and follows `only_added`. When upgrading from 0.x, existing entries with mismatched links are reported: fix them, set `only_added = true` to check only added lines, or set `check_links = false`.

### Conditional reminders

By default, only `README.md` is ignored. To skip reminders when all added or modified files are documentation at the repository root, use an anchored pattern. Subdirectory files still require a changelog update.

```ruby
changelog.ignore_files = [/\A[^\/]+\.md\z/]
changelog.check!
```

For code-only reminders, use Danger's changed files directly. Keep format validation unconditional, so an edited changelog is checked even when no code changes:

```ruby
changed_files = git.modified_files + git.added_files + git.deleted_files
changelog.have_you_updated_changelog? if changed_files.any? { |file| file.start_with?('lib/') }
changelog.is_changelog_format_correct?
```

Other policies can use the same separate checks, such as reminding only for changes larger than 50 lines unless the pull request is marked trivial:

```ruby
declared_trivial = github.pr_labels.include?('trivial')
changelog.have_you_updated_changelog? if git.lines_of_code > 50 && !declared_trivial
changelog.is_changelog_format_correct?
```

The label example uses the GitHub plugin; adapt the condition to your provider. Do not also call `check!` in these conditional examples, because it would run the reminder unconditionally.

## Checks

All checks accept the same configuration keywords: `filename`, `format`, `placeholder_line`, `ignore_files`, `strict_semver`, `unreleased_labels`, `unreleased_heading`, `only_added`, `check_intent`, `intent_words`, and `check_links`. Each uses only the relevant settings.

### changelog.check!

Run all checks with defaults, including `have_you_updated_changelog?`, `is_changelog_format_correct?`, and `entries_in_unreleased_section?`. When enabled, intent validation runs after those checks pass.

```ruby
changelog.check!(filename: 'CHANGES.md', placeholder_line: nil)
```

As before, format validation runs only if the update reminder passes. The deprecated `check` also accepts keyword overrides and its legacy positional format, without modifying global defaults.

#### changelog.have_you_updated_changelog?

Checks whether you have updated CHANGELOG.md.

```ruby
changelog.have_you_updated_changelog?(filename: 'CHANGES.md', ignore_files: [/\.md$/])
```

![](images/have_you_updated_changelog.png)

#### changelog.is_changelog_format_correct?

Checks whether the CHANGELOG format is correct.

```ruby
changelog.is_changelog_format_correct?(filename: 'CHANGES.md', format: :keep_a_changelog)
```

The change predicates `changelog_changes?` and `file_changes?` accept the same keywords, for example `changelog.changelog_changes?(filename: 'CHANGES.md')`.

![](images/is_changelog_format_correct.png)

## What Isn't Checked

Some checks are better done by other tools, or depend on a project's own conventions.

* **Whether links resolve.** Private repositories, authentication and rate limits make network requests an unreliable way to fail a pull request. Run a link checker, such as [ruby-link-checker](https://github.com/dblock/ruby-link-checker), as a separate job. [`check_links`](#changelogcheck_links) compares link text with URLs without using the network.
* **Spelling and grammar.** Use [rubocop-spellcheck](https://github.com/dblock/rubocop-spellcheck), a RuboCop plugin that also checks Markdown files such as the changelog, with your project's own vocabulary. It doesn't check grammar.
* **Issue numbers in a description.** Mentioning `#123` in a sentence is often intentional, so only the links before the description are validated. A project that wants a different convention can add its own rule to its `Dangerfile`.

## Contributing

See [CONTRIBUTING](CONTRIBUTING.md).

## Copyright

Copyright (c) Daniel Doubrovkine, 2016-2019

MIT License, see [LICENSE](LICENSE.txt) for details.
