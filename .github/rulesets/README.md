# Rulesets

`main.json` and `main-history.json` are the branch protection payloads for this repository,
and `tag.json` and `version-tag.json` the tag protection payloads. They are committed because
a ruleset is applied state that lives only on GitHub: it vanishes silently on repository
recreate, rename or fork, and nothing in a clone reveals it is gone.

Each file is the source of truth. Apply it, do not hand-configure:

```bash
# create
gh api repos/<org>/<repo>/rulesets --method POST --input .github/rulesets/main.json

# update an existing one
gh api repos/<org>/<repo>/rulesets/<id> --method PUT --input .github/rulesets/main.json
```

Read back what is actually enforced — from the **rules** endpoint, not the legacy
branch-protection API, which reports `enforcement_level: off` even where a ruleset is
demonstrably active:

```bash
gh api repos/<org>/<repo>/rules/branches/main
```

It lists the rules of both branch payloads together, each with the `ruleset_id` it comes from.

The file carries only the fields the create and update endpoints accept. `id`,
`node_id`, `source` and `created_at` are server-assigned; committing them would invite
someone to edit a value the API ignores.

## main.json

**`pull_request`, 0 approvals** — a single owner cannot approve their own pull request,
so requiring one deadlocks the repository outright. The pull request is the record; the
approval count adds nothing where there is one reviewer.

Two of its fields are as GitHub holds them rather than chosen here.
`require_extra_approval_for_unattributed_changes` is `true` on the live ruleset, which the REST
reference does not document (checked 2026-10-14); it is kept at that value so applying this file
changes nothing. `dismissal_restriction` is left out: it was disabled, and the API omits it.

**`allowed_merge_methods: squash`** — no merge commits, and no rebase either. A second
parent buys nothing merging into linear history; rebase is excluded because it replays
branch commits onto main verbatim, so a check validating the pull request title never
sees them.

**`required_status_checks`** — one context per assertion, no aggregate: every job in `ci.yml`
is required by its name, and `Validate PR title` from `commit-convention.yml`. They are of these
kinds:

| contexts | assert |
| --- | --- |
| `Documents build`; `press.toml's version is the one the last release wrote`; `The templates compile, in place and scaffolded`; `A rebuild leaves the document unchanged`; `all builds the documents, not their parts or press's files` | the calibration sheet compiles, and each of the rest on its own |
| `Documents pass the audit`; `The audit passes and refuses its known cases`; one context for each layout check, named for what it asserts | the audit's passes against the calibration sheet, its known cases, and each `.github/<name>.sh` with the `.typ` it measures |
| `The release bundle installs and works`; `Every typst digest the kit pins is the release's`; `Both installers install, update and refuse as they should, install.ps1 through PowerShell 7`; `A release's commit rebuilds the bundle it published` | the bundle holds the kit and nothing else, installs as the README says and works with no just; its pins, installers and rebuild |
| each build and audit context above but the version's, again with `, on the oldest toolchain`, or as `Documents build on the oldest toolchain` and `Documents pass on the oldest toolchain`; and `The oldest toolchain is the floors press declares` | the same at the oldest typst and just `press.just` accepts, and that those are the floors press declares |
| `No invisible characters` | no soft hyphens or zero-width characters in any tracked file |
| `Every CI job is a required context, by a name GitHub keeps whole` | the jobs' names and the title check's are exactly the contexts required here, each 100 characters or fewer |
| `JSON parses` | every tracked `*.json`, including these payloads, parses |
| `Markdown lint` | every tracked `*.md` but `CHANGELOG.md`, which the release writes, passes markdownlint |
| `Workflows lint` | every workflow passes actionlint, with shellcheck on each `run:` block |
| `Shell scripts lint` | every `*.sh` in the tree, `press.just`'s recipes and the toolchain action's `run:` blocks pass shellcheck |
| `Validate PR title` | the pull request title parses as a Conventional Commit |

**`strict_required_status_checks_policy: true`** — a pull request merges only once its
checks ran against the main it lands on. Two pull requests can each pass against an older main
and fail together, and a release cut between them would ship that. The cost is an update
whenever main moves under an open pull request, which the one-at-a-time flow already pays.

These are **job names**, taken from each job's `name:` field. Renaming a job disables
that gate without a word of warning, and adding a job without adding its context here
leaves protection reading as complete while covering less. `.github/contexts.sh` fails on
either, and on a name past 100 characters, where GitHub cuts a check's name to 97 and `...`
so the context required never arrives. To change one: relax the rule, merge the change,
tighten it again, then verify against the rules endpoint.

The title, not a part of it. "Subject" is avoided above because it means two different
things in a repository that lints commits: git's subject is the whole first line, while
Conventional Commits calls the text after the colon the description and commitlint calls
that the subject. What the gate reads is the entire title string. Under squash that title
becomes the commit subject in git's sense.

**`code_scanning`, CodeQL** — findings, not jobs, are what gate here. *Analyze actions* and
*Analyze python* pass whenever the analysis ran, whatever it found, so requiring them as
contexts would assert only that CodeQL executed. This rule refuses the merge when the pull
request introduces a security alert of medium severity or higher, or any alert at error level,
and waits for CodeQL's result, which is why CodeQL runs on every pull request with no paths
filter. A false positive is dismissed in the Security tab, with a reason, rather than by
loosening the threshold.

`Lint main` is deliberately **not** required. It runs on `push` and cannot report on a
`pull_request` event, so requiring it would leave every pull request waiting on a
context that never arrives. The Pins workflow's job is not required for the same reason: it
runs weekly and by hand, never on a pull request.

**`bypass_actors`: one App, `vigario-press-release` (App ID 5116805), and nothing else** —
recording a release writes main, which no pull request does, so the Release workflow needs
exactly one exemption. It is an App installed on press alone, never an actor *type*: an
exemption by role is inherited by everything acting in that role, and on a single-owner
repository "repository admin" exempts the owner *and* every automation acting for them,
which is the whole population the rule exists to constrain. Only the Release workflow's
publish job can authenticate as the App, because its credentials are environment secrets on
`release`, which only a job running on main can read.

A bypass reaches the whole ruleset, not one rule, so this one holds only what a release
commit cannot pass: it arrives through no pull request, so nothing checks or analyses it. What
no write may do to main, delete it, rewrite it or merge into it, is `main-history.json`'s, which
exempts nobody. The App's own permissions, Contents and nothing else, keep it out of
`.github/workflows/`. A person who must push directly sets `enforcement` to `disabled` first —
a deliberate, visible act with a record.

The bypass can only be applied once the App is installed on the repository. GitHub rejects a
bypass actor it cannot resolve, and the whole update fails, not just that entry.

## main-history.json

**`deletion`, `non_fast_forward`** — the branch cannot be removed or rewritten.

**`required_linear_history`** — not the same lever as disabling merge commits in the
repository settings. Merge methods are settings: one API call re-enables them, touching
no ruleset and leaving nothing in the ruleset history. The rule holds the shape against
a setting drifting back.

**A ruleset of its own, and `bypass_actors: []`** — a bypass reaches every rule in the
ruleset that lists it, so these three sit apart from `main.json`, whose App would otherwise be
past them too. A release adds one commit to main by fast-forward and removes none, so it
passes all three as a merge does, and nothing needs to be exempt. Rulesets compose: every write
to main answers to both payloads.

## tag.json

A tag here names a release, and a repository holds the kit that release attaches, its
version in `press.toml`. One version must never name two sets of bits, so a tag is
create-once. It was applied before the first tag, `v0.1.0`, because a rule guarding a
namespace that is already written to has arrived late.

**`deletion`, `non_fast_forward`, `update`** — all three, because the first two read as
complete tag protection and are not. They stop a tag being removed or pointed backward,
but advancing a tag to a descendant is a fast-forward, so the rule written to catch a
rewrite stays silent while the name comes to cover different bits. `update` refuses any
move of a tag that already exists and still admits one that does not.

**`~ALL`**, not `refs/tags/v*` — no tag in this repository should move, whatever its name.

**No `creation` rule and `bypass_actors: []`** — nobody may change a tag, the release's App
included. A bypass reaches a whole ruleset, so an actor allowed past `creation` here would be
past `update` and `deletion` too, which would cost the only property this ruleset exists to
provide. Creating a tag is open here, so the release, whose App creates its tag when it
publishes, needs no exemption; who may create a version's tag is `version-tag.json`'s.

Read both tag payloads back by id, since the rules endpoint answers for branches only:

```bash
gh api repos/<org>/<repo>/rulesets --jq '.[] | select(.target == "tag") | [.id, .name]'
gh api repos/<org>/<repo>/rulesets/<id>
```

And prove it rather than read it, on a scratch tag rather than a release. The release
workflow creates its tag at the moment it publishes, and an immutable release locks the tag
as well, so a refusal on a released tag no longer says which of the two refused it. Push
`probe/tag-ruleset` at one commit, then try to move it with
`git push --force origin <other-commit>:refs/tags/probe/tag-ruleset`: the push must be
refused, and so must deleting it. Removing the probe then takes `enforcement: disabled`,
which is a visible act with a record, and re-enabling it at once.

## version-tag.json

**`creation`, with the release's App its one bypass actor** — only a release names a version.
The Release workflow derives the next version from the newest `v` tag, through cocogitto, so a
`v` tag anything else made would steer it: a stray `v9.0.0` on `v0.10.0`'s commit makes the next
release `v10.0.0`, and a stray `v0.11.0` on main's head leaves 0.11.0 never published, with the
changelog listing everything merged before it under a `v0.11.0` that was never released. Under
`tag.json` neither could be deleted. Any other tag stays open to create.

**`refs/tags/v*` and `refs/tags/v*/**/*`** — each covers what the other misses. A ruleset
matches a ref as a path, and `*` stops at a slash, so `refs/tags/v*` alone leaves `v9.0.0/x` to
anyone, and `refs/tags/v*/**/*` alone leaves `v9.0.0`. `git tag --list 'v*'` lists both.

**A ruleset of its own** — a bypass reaches every rule of the ruleset that lists it, so the
App's exemption is on `creation` and nothing else, and `tag.json`, which exempts nobody, keeps
every tag from moving, the App's own included.

## The Actions policy, `workflow-lockfile`

Not a ruleset, and not in a file: the API reads an Actions policy and cannot write one, so it is
set by hand, in Settings → Actions → Policies.

| field | value |
| --- | --- |
| name | `workflow-lockfile` |
| protection | Require lockfile (`require_lockfile`) |
| target | all workflows (`~ALL`) |
| status | Active |

A workflow names each action by its release tag, and `.github/workflows/actions.lock` records
the commit each tag named. A tag can be moved, and the lockfile is what holds a workflow to the
commit that was reviewed. Written down and not switched on, it would bind only what it records:
a workflow added later would run whatever its tags point at. The policy refuses to start any
workflow the lockfile does not record, one that uses no action included. The repository's
setting that requires an action pinned to a full-length commit stays on beside it, and takes
the lockfile's commit in place of one written in the workflow.

The refused run ends as a startup failure and names nothing: CI's `gh actions-lock --verify`
says which workflow or action the lockfile is missing. Read the policy back with:

```bash
gh api repos/<org>/<repo>/actions/policies
gh api repos/<org>/<repo>/actions/policies/<id>
```

## Why this repository is worth protecting more than most

Every repository that builds a document holds a copy of press from a release. A bad commit
on `main` here reaches all of them with the next release, and nothing in them checks it
again: what they install is what this branch was.
