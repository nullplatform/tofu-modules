# Contributing

CI and the release enforce the rules below. Each one says how to check it before you push, and what happens if
you don't.

## Set up once

```sh
npm ci
```

This installs commitlint and the git hooks in `.husky/`. On every commit they lint the message, check the branch
name and, when `tflint` is installed, look for unused declarations in the modules you changed.

The format, validate and test hooks are in `.pre-commit-config.yaml`. `pre-commit install` refuses to run once
husky has set `core.hooksPath`, so run them over your branch with [pre-commit](https://pre-commit.com) instead:

```sh
pre-commit run --from-ref origin/main --to-ref HEAD
```

## Branch name

`<type>/<description>`, where `<type>` is one of `feat`, `feature`, `fix`, `docs`, `style`, `refactor`, `perf`,
`test`, `build`, `ci`, `chore`, `revert`. For example: `feat/eks-node-groups`.

- **Check:** the husky hook refuses a commit on any other branch name, `main` aside.
- **If missed:** `branch-name / Validate Branch Name` fails. Push the work to a correctly named branch and open the
  pull request from it.

## Commit messages

[Conventional Commits](https://www.conventionalcommits.org/) with the types above, a header of at most 100
characters, and a subject that is not in sentence case, start case, PascalCase or upper case: `fix(eks): add node
groups`, not `fix(eks): Add node groups`.

`commitlint / build` lints **every commit** of the pull request, not only its title or its last commit. Merge
commits are exempt.

- **Check:** the husky hook lints each message as you commit. Before you push, lint the whole branch:

  ```sh
  npx commitlint --from origin/main --to HEAD
  ```

  It uses the repo's `commitlint.config.js`. CI applies the same rules, except that it does not limit the length
  of body and footer lines.
- **If missed:** a later commit does not fix it. Reword the commit (`git rebase -i origin/main`) and push with
  `git push --force-with-lease`.

## Module READMEs

Most module READMEs are generated. When a release is prepared, every directory whose `.tf` files changed since
the last release gets a new AI-written README. Only the part between `<!-- BEGIN_TF_DOCS -->` and
`<!-- END_TF_DOCS -->` is kept, and terraform-docs refills it. A README is left alone when the `BEGIN_AI_METADATA`
block at its end holds a `"hash"` equal to the hash of the module's current `.tf` files.

If you write or edit a README by hand, keep that block and set its hash after your last `.tf` change. Any later
change to the module's `.tf` files makes the hash stale again.

```sh
# Once, next to your clone of this repo:
git clone --depth 1 https://github.com/nullplatform/actions-nullplatform.git ../actions-nullplatform
# From the root of this repo: prints the hash the release computes for <module-dir>.
node -p 'require("../actions-nullplatform/.github/scripts/generators/terraform.js").prepareContext(process.argv[1]).contentHash' <module-dir>
```

The command runs the release's own code. The release compares only the block's `hash`, so a new hand-written
README can copy the block from a generated one and update it.

- **If missed:** the release pull request replaces the README, and the hand-written text is gone from `main` once
  that release merges.

Each release also rewrites every `?ref=vX.Y.Z` in module READMEs to the version it cuts, so any released version
will do when you write one.

## Tests

A module with tests (`*.tftest.hcl`) must be listed exactly once in a `modules:` list of
`.github/workflows/tofu-test.yml`, in the job whose OpenTofu version and setup it needs. Each list is one line, so
two open pull requests that add modules to the same job conflict on it: keep both entries.

- **Check:**

  ```sh
  ./scripts/check-test-coverage.sh
  (cd <module-dir> && tofu init -backend=false && tofu test)
  ```

- **If missed:** `All module tests passed` fails.

## Checks on a pull request

A pull request merges with one approving review, a branch that is up to date with `main`, and these checks green:
`branch-name / Validate Branch Name`, `commitlint / build`, `All module tests passed`, `trivy / Trivy IaC Scan`
and `validate / build`.

- **Trivy** fails on HIGH and CRITICAL misconfigurations anywhere in the repo, except those in `.trivyignore`. CI
  runs Trivy v0.74.0:

  ```sh
  trivy config --severity HIGH,CRITICAL --exit-code 1 --skip-dirs .terraform .
  ```

- **Lint changed Terraform** is not required. It fails on unused declarations and on new moving version references
  (see `VERSIONS.md`) in the modules you changed:

  ```sh
  tflint --chdir=<module-dir> --config="$PWD/.tflint.hcl" --only=terraform_unused_declarations
  ./scripts/check-version-pinning.sh $(git diff --name-only origin/main...HEAD -- '*.tf')
  ```

- **Report drift** is not required. It fails when the Ready-to-paste block of `VERSIONS.md` sets a variable its
  module does not declare, so update that block when you rename or remove one of those variables.
  `./scripts/check-versions-upstream.sh` exits with 3 in that case.

## When `main` moves

`main` moves with every merge, and again when a `feat` or `fix` is released: the release workflow opens a release
pull request and merges it once its checks pass. Your branch must be up to date with `main` before it can merge.
Merge `main` in: a merge needs no force-push, and its commit passes commitlint.

```sh
git fetch origin && git merge origin/main && git push
```
