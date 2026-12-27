# plan-then-build

Two GitHub Copilot agents that change Terraform code, with a rule that no module change merges without an approved plan.

I built this as hands-on practice for the GH-600 (GitHub Certified: Agentic AI Developer) exam.

## How it works

```mermaid
flowchart TD
    A[Request] --> B[Planner<br/>writes a plan]
    B --> C{I review it}
    C -->|Needs changes| B
    C -->|APPROVED| D[Implementer<br/>changes code]
    D --> E[Pull request]
    E --> F{plan-gate check}
    F -->|Fail| G[Merge blocked]
    F -->|Pass| H[I review<br/>and merge]
```

| Part | What it does |
|---|---|
| [Planner](.github/agents/planner.agent.md) | Can read and search only. Writes a plan marked `DRAFT`. |
| [Implementer](.github/agents/implementer.agent.md) | Can edit files and run commands. Told to act only on an approved plan. |
| [plan-gate](.github/workflows/plan-gate.yml) | Checks for an approved plan, then runs the Terraform tests. |
| Branch rule on `main` | Requires a pull request and a passing `plan-gate`. |

## Example: adding bucket versioning

1. The Planner wrote [this plan](plans/001-bucket-versioning.md), and I approved it.
2. The Implementer changed only the two files the plan listed.
3. I set the plan back to `DRAFT` to test the gate. The check failed and GitHub blocked the merge.
4. I approved the plan again, the check passed, and I merged [the pull request](https://github.com/tre-mac/plan-then-build/pull/1).

![Failed plan-gate run, first screenshot](docs/failed-gate-1.png)
![Failed plan-gate run, second screenshot](docs/failed-gate-2.png)

## Run the tests

You need Terraform 1.7 or newer. The tests use a mock AWS provider, so no AWS account is needed.

```bash
terraform -chdir=modules/s3-bucket init
terraform -chdir=modules/s3-bucket test
```

## Known limits

- The gate checks that a plan says `APPROVED`, not who approved it. An agent with edit access could change that word, so I review every pull request before merging.
- The gate doesn't compare the changed files with the plan's file list. I check that by hand.