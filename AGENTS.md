# Agent Instructions

Before starting any task in this repository:

1. Run `make agents/sync`. It writes the shared Plus3 IT instructions for this repository's tardigrade-ci version to `.agents/plus3it/AGENTS.md`.
2. Read `.agents/plus3it/AGENTS.md` and follow it together with this file. If the sync fails, tell the user, and don't guess the conventions.

These rules always apply, even without the shared instructions:

- Don't push, open pull requests, publish releases, or apply infrastructure changes unless the user asks. List those steps for a person in your final report.
- Don't edit files under `.agents/plus3it/`; they are generated and overwritten by the sync.

@.agents/plus3it/AGENTS.md


## Repository-specific

### Purpose

cfn-collibra holds CloudFormation templates, Jenkins pipeline definitions, and a backup script that deploy the components of Collibra Data Governance Center into AWS. See `docs/Project_Notes.md` for the design notes.

This repository is a set of CloudFormation templates and supporting scripts. It has no application code and no Terraform.

### What not to run

The templates and the Jenkins pipelines create and change real AWS resources (stacks, EC2 instances, S3 buckets, IAM roles, Route 53 records). Don't deploy a template, run `aws cloudformation` commands that create or update stacks, or run the pipelines in `TestStuff/Jenkins/`. A person does that.

`SupportFiles/DGCbackup.sh` is installed on a Collibra console node and calls its local REST API. Don't run it.

### Checks you can run

- `make lint`: the tardigrade-ci lint targets. It includes `cfn/lint`, which runs cfn-lint on `Templates/*.tmplt.*` because the `Makefile` overrides `FIND_CFN`.
- `make cfn/lint`: runs only cfn-lint on the templates.
- `make ec/lint`: checks `.editorconfig` rules.
- `make sh/lint`: lints `SupportFiles/DGCbackup.sh` and `Misc/NOOP.sh`.
- `make json/lint` and `make yaml/lint`: lint the `.json` and `.yaml`/`.yml` files.

### Files

- `Templates/` — CloudFormation templates, named `make_collibra*.tmplt.*`. Each template exists as a `.json` and a `.yaml` file. The Jenkins pipelines that deploy the S3, IAM, security group, ELB, and Route 53 stacks read the `.json` files.
- `TestStuff/Jenkins/` — Jenkins pipeline definitions (`standalone-*` and `formInput-*`), plus `JenkinsAgentPerms.json`. Its `README.md` describes them.
- `SupportFiles/DGCbackup.sh` — cron backup script that runs on the Collibra console node and uploads backups to S3
- `docs/` — notes on the design, backups, and SES inbound and outbound email
- `Misc/NOOP.sh` — placeholder shell script
- `scratch/` — its `.gitignore` ignores everything except itself

### Testing

There are no automated tests. CI runs only the lint checks, and nothing validates the templates against AWS. The templates suppress two cfn-lint checks in their `Metadata`: `W2010` in `make_collibra-dgc_EC2-standalone.tmplt.*` and `W3045` in `make_collibra_S3-bucket.tmplt.*`. Run `make lint` and the targets in "Checks you can run".

### CI/CD

- `.github/workflows/lint.yml` (workflow name "Run lint and static analysis checks") runs on every pull request. It calls the reusable workflow `plus3it/actions-workflows/.github/workflows/lint.yml`, pinned to a commit. That workflow runs two jobs:
    - `tardigradelint` runs `make docker/run target="lint"`.
    - `actionlint` checks the workflow files with `reviewdog/action-actionlint`.

`.mergify.yml` approves and merges Dependabot pull requests. `.github/dependabot.yml` updates GitHub Actions and the Dockerfile weekly, in one group per ecosystem.

### Releases

This repository is not versioned or released: it has no `.bumpversion.cfg`, `CHANGELOG.md`, release workflow, or tags. Skip the version-bump steps in "Before you finish".
