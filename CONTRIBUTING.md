# Contributing

CI and the release enforce the rules below; each says how to check it before you push. Commands run from the
repository root, with `origin` pointing at this repository (from a fork, use the remote that does). You need Node.js
and OpenTofu, plus tflint and Trivy for the checks that use them.

## Set up once

```sh
npm ci
```

This installs commitlint and the `.husky/` git hooks, which check each commit's branch name and message and, when
tflint is installed, unused declarations in the modules you changed.

## Branch name

`<type>/<description>`, with `<type>` one of `feat`, `feature`, `fix`, `docs`, `style`, `refactor`, `perf`,
`test`, `build`, `ci`, `chore`, `revert`: `feat/eks-node-groups`. The hook refuses other names. If missed,
`branch-name / Validate Branch Name` fails: open the pull request from a correctly named branch.

## Commit messages

[Conventional Commits](https://www.conventionalcommits.org/) with those types, a header of at most 100 characters,
and a subject not in sentence case, start case, PascalCase or upper case: `fix(eks): add node groups`, not
`fix(eks): Add node groups`. `commitlint / build` lints every commit of the pull request, merge commits aside. The
hook lints each message as you commit; this lints the whole branch, including commits made without the hook:

```sh
npx commitlint --from origin/main --to HEAD
```

CI applies the same rules, minus the limit on body and footer line length. A later commit does not fix a bad one:
reword it (`git commit --amend`, or `git rebase -i origin/main`) and `git push --force-with-lease`.

Write the pull request title the same way: nothing lints it, but a squash merge of several commits makes it the
commit on `main`, and the release builds its version and changelog from those commits.

## Module READMEs

When a release is prepared, each directory whose `.tf` files changed since the last release gets a new AI-written
README, keeping only the part between `<!-- BEGIN_TF_DOCS -->` and `<!-- END_TF_DOCS -->`, which terraform-docs
refills. The generator skips a README whose `BEGIN_AI_METADATA` block holds the `"hash"` the release computes from
the module's `.tf` files.

A README you write or edit by hand needs that block (copy one from a generated README), with its `"hash"` set,
after every `.tf` change, to the output of:

```sh
# Once, next to your clone:
git clone --depth 1 https://github.com/nullplatform/actions-nullplatform.git ../actions-nullplatform
# The release's own code:
node -p 'require("../actions-nullplatform/.github/scripts/generators/terraform.js").prepareContext(process.argv[1]).contentHash' <module-dir>
```

If missed, the release pull request replaces the README, and the hand-written text leaves `main` when it merges.
Each release also sets every `?ref=vX.Y.Z` in module READMEs to the version it cuts.

## Tests

A module with tests (`*.tftest.hcl`) belongs in exactly one job's module list in `.github/workflows/tofu-test.yml`,
the one whose OpenTofu version and setup it needs; a module without tests in none. Each list is one line, so two
pull requests adding modules to one job conflict there: keep both entries. With your test files committed:

```sh
./scripts/check-test-coverage.sh
./scripts/tofu-test.sh $(git diff --name-only origin/main...HEAD)
```

If missed, `All module tests passed` fails.

## Checks

A pull request merges with one approving review, a branch up to date with `main`, and green
`branch-name / Validate Branch Name`, `commitlint / build`, `All module tests passed`, `trivy / Trivy IaC Scan` and
`validate / build`.

`validate / build` runs `tofu init`, `tofu fmt -check` and `tofu validate` in the repository root, which has no
`.tf` files, so it checks no module. Check each module you changed yourself:

```sh
tofu fmt -check -recursive <module-dir>
(cd <module-dir> && tofu init -backend=false -lockfile=readonly && tofu validate)
```

Trivy fails on HIGH and CRITICAL findings not in `.trivyignore`:

```sh
trivy config --severity HIGH,CRITICAL --exit-code 1 --skip-dirs '**/.terraform' .
```

Two checks that are not required can also turn red:

- **Lint changed Terraform**, on unused declarations and new moving version references (see `VERSIONS.md`):
  `tflint --chdir=<module-dir> --config="$PWD/.tflint.hcl" --only=terraform_unused_declarations` and
  `./scripts/check-version-pinning.sh <file>...`.
- **Report drift**, when the Ready-to-paste block of `VERSIONS.md` stops matching the modules, as after renaming a
  variable it sets: `./scripts/check-versions-upstream.sh` then exits with 3.

## When `main` moves

`main` moves with every merge, and again when a `feat` or `fix` is released, usually within minutes: the release
workflow opens a release pull request and merges it once its checks pass. To merge, bring `main` in. A merge needs
no force-push, and its commit passes commitlint:

```sh
git fetch origin && git merge origin/main && git push
```
