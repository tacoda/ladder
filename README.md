# ladder

**Constraints and capabilities on one ladder, as an [iii](https://iii.dev)
worker.** A rule is carried at the rung that can actually enforce it, and moving
it is one call.

```bash
iii worker add ladder
```

## The idea

A **constraint** is what an agent may not do. A **capability** is what it may.
They are usually built as unrelated features and they are the same shape: a
ladder of decreasing reliance on a model choosing correctly, owned by one of
three levels, carried either by telling or by running.

Each rung puts the thing further out of reach of what it governs.

| Rung | Constraint | Capability |
|---|---|---|
| 0 | `prose` — stated, nothing enforces it | `described` — text the model may ignore |
| 1 | `grant` — the function was never handed over | `project` — the repo's own files |
| 2 | `hook` — the project's own hook refuses | `team` — travels to every repository |
| 3 | `turn` — a callback refuses before the target runs | `org` — runs whether a turn wants it |
| 4 | `delivery` — the gate, over the finished diff | `tool` — registered code, identical every time |
| 5 | `ci` — outside, on the pull request | |

**The two ladders are joined at the grant.** Constraint rung 1 and the
capability floor are one mechanism seen from opposite ends: withholding a
function and never granting it both resolve to "is this in the allow list".

## A primitive is two files with one name

```
rules/no-secrets.md      the constraint, in prose
rules/no-secrets.py      def check(path, content, context) -> list
```

That pairing is the whole declaration. **Dropping the `.py` beside the `.md`
moves the rule from prose to hook and from feedforward to feedback, with nothing
else edited.**

Five axes, and only one is written down:

| Axis | Question | How it is known |
|---|---|---|
| **kind** | rule, command, skill, agent, mcp, eval | the directory |
| **side** | may not, or may | follows from the kind |
| **layer** | project, team, org | the directory, or `layer:` |
| **rung** | where is it carried | the layer, plus whether a script exists |
| **direction** | feedforward or feedback | whether a script exists |

The rest are derived because **a field can disagree with the file it is in**. A
`direction: feedback` on a rule with no script is exactly the claim this model
exists to make impossible, so nothing is allowed to make it.

## Feedforward, feedback, and what feedback is worth

**Feedforward** shapes the turn before it acts: prose it reads, a procedure it
loads. It cannot be relied on, because nothing measures whether it was followed.

**Feedback** runs. It can be relied on, and there are two grades:

- **deterministic** — a script. The answer does not depend on anybody's opinion.
- **inferential** — a `grades:` description a model judges against, for what no
  predicate can decide. Weaker evidence, so it is named rather than blended in.

`ladder::list` reports `measured_share`: the fraction of your ladder that runs
rather than hopes. This does not make feedforward reliable. It makes the gap
visible and counted, which is what the ladder is for.

## The lifecycle

One verb moves either side. A constraint climbs by having its number changed and
its generated hook follows; a capability climbs by having its files moved outward
and its declared layer follows.

```bash
iii trigger ladder::add  --json '{"id":"no-secrets","kind":"rule","layer":"team","script":true,"why":"A leaked key costs a rotation"}'
iii trigger ladder::move --json '{"id":"no-secrets","move":"promote","to":"turn"}'
iii trigger ladder::move --json '{"id":"no-secrets","move":"carry","at":"delivery"}'
iii trigger ladder::move --json '{"id":"triage","move":"promote","to":"team"}'
iii trigger ladder::move --json '{"id":"stale-rule","move":"remove"}'
```

Pass `dry_run: true` to see the plan without applying it. The plan is the same
object either way, so a dry run is honest rather than a second code path.

**What it refuses, and why none of these is a flag to pass:**

- **A mechanical rung with nothing that runs.** It would report itself, refuse
  nothing, and look enforced on every dashboard. The missing half is the work.
- **`ask` anywhere but rung 3.** Only `pre-trigger` can park a call and wait for
  a person, so the policy would silently become something else.
- **Dropping the last rung.** That is a deletion wearing a move's clothes;
  `remove` says it out loud.
- **A locked primitive**, without `force`. It is meant to be a deviation
  somebody sees.

**Removal is half the work**, and the one nobody does unprompted. A primitive
nothing enforces is still loaded into the context of every turn that touches what
it is about, diluting the attention available to the ones that matter.

## Functions

| Function | What it does |
|---|---|
| `ladder::gate` | the `pre-trigger` hook. Refuses a call in the primitive's own words |
| `ladder::list` | everything on the ladder, both sides, with rungs and catches |
| `ladder::explain` | one primitive, and what each rung it names can actually *see* |
| `ladder::evaluate` | ask about a proposed write at any rung, without being a turn |
| `ladder::move` | promote, demote, carry, drop, remove |
| `ladder::add` | scaffold a new primitive on the rung its level implies |

Only the hook needs an engine. Every other row decides with a loader and a pure
function, so the same handlers answer from a command line:

```bash
make check                                      # what loads here, and what is wrong
make move ID=no-secrets MOVE=promote TO=turn    # dry-run unless APPLY=1
```

Requiring a running engine to try the lifecycle would put the cost in the wrong
place, since the lifecycle is the half of this model worth trying before adopting
it. The bus and the command line reach the same functions, so what worked in one
works in the other. **`move` inverts one default:** it applies on the bus, where a
caller has already decided, and dry-runs here, where somebody is finding out.

## It announces what it refused

`ladder::refused` is a trigger type this worker emits whenever a constraint
refuses or holds a call. It carries the primitive, the rung that caught it, the
reason given to the model, and what the call was about.

```bash
iii trigger engine::register_trigger --json '{"type":"ladder::refused","function_id":"myaudit::record"}'
```

**The deciding is this worker's job; the remembering is not.** A log that lives
inside the thing it audits is not independent of it, so ladder counts catches in
memory for `ladder::list` and announces every refusal for somebody else to keep.
Bind an audit worker, a Slack notifier, or both.

`ladder::gate` binds itself on `harness::hook::pre-trigger` at startup, the same
way `approval-gate` does. It sits in front of **every** call, including calls to
workers nobody here wrote, which is what makes reaching for stock tools safe: a
turn that writes through a shell heredoc meets the same constraint as one that
uses an editing tool.

## Adaptation and specialisation

The higher the layer, the more general the statement must be, so a lower one can
say how it is met here.

> **org**: every service authenticates its callers.
> **project**: this Rails service uses Devise, in `config/initializers/devise.rb`.

Two different things a lower layer can do, and only one is an override:

| Relationship | Declared by | Higher one still applies? |
|---|---|---|
| adaptation, permitted | same `id`, higher one unlocked | no — replaced, and recorded |
| adaptation, refused | same `id`, higher one `locked` | yes — the attempt is recorded |
| **specialisation** | `implements: <id>` | **yes** — both are checked |

A specialisation inherits the standard's rung as a floor and may go higher, never
lower: that is a repository quietly weakening a standard by implementing it
badly. **Locking forbids disagreement; it does not forbid saying how.**

## Writing a check

```python
# rules/no-secrets.py
import re

PATTERN = re.compile(r"(sk-ant-|BEGIN PRIVATE KEY)")


def check(path: str, content: str, context: dict) -> list:
    """Return one finding per offending line, or an empty list."""
    return [{"line": n, "why": "a credential in source"}
            for n, line in enumerate(content.splitlines(), 1)
            if PATTERN.search(line)]
```

It imports nothing from ladder, so you can run it standalone. Findings may be
strings, dicts, or objects; the shapes are normalised rather than rejected,
because a check is somebody else's code often written in five minutes.

**A check that raises is a finding, not a pass.** Every gate fails open on its
own bug otherwise, which is the one failure mode a gate may not have: a rule that
stops working silently is worse than one never written, because the dashboard
still says it is enforced.

To write a check in another language, register it as a function on the bus and
name its function id where the script path would go.

## The repository's own permissions

A repository that uses Claude Code already wrote down what it does not want an
agent doing, in `.claude/settings.json`. ladder honours it without the repository
having to say it twice, **at two rungs, because the entries are two different
kinds of thing**:

```json
{"permissions": {"deny": ["Bash", "Bash(php *)"]}}
```

`Bash` names a whole tool, so it is *withheld*: rung 1, the capability is not
there. `Bash(php *)` names an **argument**, and dropping the shell because one
command pattern is denied would be a different and much larger rule, so it is
carried at rung 2 and the matching call is refused.

`ask` subtracts like `deny`. There is no human inside an unattended turn, and a
factory reading "ask" as "yes" has answered a question nobody put.

**It does not parse the shell.** `make test && php artisan migrate` does not
match `php *` and is not refused, for the same reason rung 3 does not guess what
`sed -i` will write. That is exactly why a constraint that matters names rung 4
as well.

`allow` is not read: treating it as a grant would let a repository widen its own
permissions by writing a file.

## Where it has to run

**ladder needs to see the repository it is judging.** `iii worker add ../ladder`
runs it in a microVM with only its own source mounted, so the target repository
does not exist inside that sandbox: it reads a `.claude/settings.json` from a
path that is not there and reports a repository with no permissions, which looks
exactly like permissions that are not enforced.

It now says so instead. A repository it cannot open is a problem on every answer,
because an empty project layer and an unreadable one produce the same ladder and
mean opposite things. A caller that *can* see the repository may also pass the
settings file's text as `permissions`, which covers rung 2 without a mount:

```bash
iii trigger ladder::evaluate --json '{"repo":"../app","permissions":"{\"permissions\":{\"deny\":[\"Bash(php *)\"]}}"}'
```

Project *rule files* still need the checkout, so run it as a host process:

```bash
III_URL=ws://localhost:49134 LADDER_HOME=. python src/main.py
```

## Configuration

Conventions, all overridable. A single-project deployment configures nothing.

```
LADDER_REPO   the repository whose project-layer primitives to load (default: cwd)
LADDER_HOME   where the org and team layers ship from (default: this worker)
```

```
{ladder}/org/rules/*.md        {ladder}/org/skills/*.md
{ladder}/team/rules/*.md       {ladder}/team/skills/*.md
{repo}/.ladder/rules/*.md      {repo}/.claude/rules/*.md
```

## What this deliberately does not do

**It does not make feedforward reliable.** A skill is still a thing a model may
ignore. This makes that visible and counted, not fixed, because it cannot be
fixed. That is what the ladder is for.

**It does not add a declarative predicate format.** A YAML matcher cannot be
linted or unit-tested with real tools. Checks stay code in a file, or a function
on the bus.

**It does not give the model a vote on determinism.** Direction is derived from
whether the code exists, so nothing can label itself measured.

**It does not read inside a shell command** to guess what file that command would
write. Parsing shell to guess would make the check a different rule wearing this
one's authority. That is exactly why a constraint that matters names rung 4 too.

**It does not commit.** A change to a primitive is a change to a repository, and
goes through whatever that repository does with changes.

## Status

Early. The model and the lifecycle are covered by 78 tests that need no engine.
The hook is bound and answered against harness 1.8.7; the live contract tests are
not written yet.

## License

MIT.
