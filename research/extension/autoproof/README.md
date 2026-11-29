# Table of content

- [AutoProof](#autoproof)
	- [Dependencies](#dependencies)
	- [Tests](#tests)
- [Code Guidlines](#code-guidlines)
	- [General rules:](#general-rules)
		- [Requirements](#requirements)
		- [Comments](#comments)
	- [Pull Requests \[PR\]](#pull-requests-pr)
		- [Naming:](#naming)
		- [Fix 🪲](#fix-)
		- [Ref 🔀](#ref-)
		- [Feat ✨](#feat-)
		- [Exp 🧪](#exp-)
	- [Commits](#commits)
		- [Stage 0](#stage-0)
		- [Stage 1](#stage-1)
		- [Stage 2](#stage-2)
		- [Stage 3](#stage-3)
	- [Code Quality](#code-quality)
	- [Merging](#merging)
		- [Merge Conflicts](#merge-conflicts)
		- [Merge Review](#merge-review)
			- [Reviewer duties](#reviewer-duties)
		- [External PR](#external-pr)
			- [TODO: When external contribute we need to make them transfer copy right to us.](#todo-when-external-contribute-we-need-to-make-them-transfer-copy-right-to-us)
	- [Issue Template](#issue-template)
		- [Motivation](#motivation)
		- [Components](#components)

# AutoProof
This repository is based on EiffelStudio with AutoProof extensions.

## Dependencies
The AutoProof toolchain uses:

* **EiffelStudio** 24.05 to compile Reif
* **Boogie** 3.5.8 on **.NET** 8
* **Z3** 4.11.2

## Installation

See the [installation instructions](/docs/installation.md) for the Boogie
tool installation and for linking the matching AutoProof support files.

## Verify from the command line

`-verify` and `-autoproof` are aliases for the same command. Place compiler
options first, followed by either spelling and its targets and settings.
Both spellings return a nonzero exit status when verification fails.

```sh
ec -config project.ecf -verify printtime:false MY_CLASS.my_feature
ec -config project.ecf -autoproof printtime:false MY_CLASS.my_feature
```

Targets can be class names, qualified feature names or Eiffel source paths.
Use `group:name` to select a cluster or `collection:cluster` to select project
clusters. Shared settings accept key-value and legacy flag syntax. When a
setting appears more than once, its last value wins. Repeated `-verify` arguments are accepted after the first spelling.
`-boogie` accepts the same arguments and reports proof failures through its
output while preserving the legacy process exit behavior.

## Split a long proof

A check labelled `split_here` starts a separate Boogie verification condition at
that point. AutoProof still verifies the check itself and the surrounding code.

```eiffel
check split_here: index_ = 0 end
```

When AutoProof expands a statically known invariant at `wrap`, a routine note
starts a separate split before each listed clause. Each clause still has to be
proved.

```eiffel
note
	split_invariants: "owns_definition", "cells_linked"
```

## Proof status in EiffelStudio

Use the feature or class context menu to start AutoProof. The AutoProof tool
keeps the latest outcome for each verification obligation during the session.
Use its successful-results filter to review proved features. The feature menu
shows the status for the ordinary routine in the selected class context, while
the overview also includes creation obligations and generic instantiations.

Proof status is scoped to the compiled project. AutoProof clears the overview
when the project closes, compilation starts, the IDE detects edited sources,
or a theory file used by a proof changes. It also clears the status for a
target before proving that target again. Compilation invalidates the whole
overview, including proofs of unrelated features. Test outcomes continue to
appear in AutoTest.

## Tests
There are automated tests for AutoProof
located in `research/extension/autoproof/framework/eiffel2boogie/tests`.
Check that [directory's README](/research/extension/autoproof/framework/eiffel2boogie/tests/README.md)
for details on how to write and run tests.

### Base2 verification

Use the `base2` scope to check all 49 annotated Base2 classes without
expected-failure exemptions. Run it from a scratch directory with the absolute
paths to the repository and built AutoProof batch compiler.

```sh
bash "$repo/research/verify_autoproof_base.sh" "$ecb" \
  "$repo/research/extension/autoproof/library/base" "$PWD/base2-report.md" base2
```

The Base2 profile gives each class or focused proof up to 1,800 seconds. It
uses one Boogie process at a time and gives each verification condition or
split up to 240 seconds. The runner records both AutoProof and Boogie output.
Use Boogie 3.5.8 and Z3 4.11.2 to reproduce the CI solver setup. The variables
`AP_CLASS_TIMEOUT_SECONDS`, `AP_SOLVER_TIMEOUT_SECONDS`, and `AP_FORKED_WORKERS`
override the budgets and the number of Boogie processes.

## Tests
There are automated tests for AutoProof
located in `research/extension/autoproof/framework/eiffel2boogie/tests`.
Check that [directory's README](/research/extension/autoproof/framework/eiffel2boogie/tests/README.md)
for details on how to write and run tests.

Tests are also executed in CI, so you can check the workflow files for examples
of running tests.


# Code Guidlines
🙌 **Thanks for contributing**

Please follow these guidelines when submitting code.

## General rules:
- 🚫 Don't push on main
	1. 🌿 Create a branch
	2. ↩️ Make a pull request
- 📏Branches follow a [naming convention] (#pull-requests-pr)
- 📜Merging is done by a [protocol](#Merging)


### Requirements
1. No dead code🧟
	- No commented out code
	- No code which was never used
2. Non-obvious features have a descriptive [comment](#Comments) ✒️
3. Variable names are descriptive 💇
	- no `foo`, `bar` but `is_first_reachable`
	- no `n1`, `n2` but `ancestor`, `child`
	- no `i`, `j`, `k` but `row`, `column`
4. Meaningful contracts are present📄 (checks and postconditions are often good documentation)
5. Feature length < 100 LOC 📏 (This is not a hard requirement, but often you should refactor the feature if it becomes too long)
6. Resolve `ToDo` comments when possible ⚠️
7. `ToDo` comments are precise enough that anyone can understand it to fix it later. ⚠️✨
8. Add tests for your feature if their function is not trivial 👷 (tests are good documentation)
9. Improve decoupling 🪓 (If you can meaningfully split a feature into two → do it)
10. Add subclusters to give structure to classes 👨👶
### Comments
These rules are heavily inspired from the [stackoverflow.blog](https://stackoverflow.blog/2021/12/23/best-practices-for-writing-code-comments/)
1. Good code is better than comments.
2. Comments should not duplicate the code.
3. Good comments do not excuse unclear code.
4. If you can't write a clear comment, there may be a problem with the code.
5. Comments should dispel confusion, not cause it.
6. Explain unidiomatic code in comments.
7. Provide links to the original source of copied code.
8. Include links to external references where they will be most helpful.
9. Add comments when doing workarounds.
10. Use comments to mark incomplete implementations.

## Pull Requests [PR]
### Naming:
$\{Category\}-\{Name\}$</br>
where</br>
$Category \in \{Fix, Exp, Feat, Ref\}$</br>
$Name$ is free-text

### Fix 🪲
PR **fixing** a problem in the code.
- It does not change the behavior of the rest of the code.
### Ref 🔀
PR **refactoring** parts of the code.
- don't change the behavior of the code.
	- Functional tests should behave the same before and after
	- Clients of the libraries should not notice a change
- reorganize some code
- add comments
- fuse or split {classes, functions, procedures, attributes}
- improve performance
### Feat ✨
PR introducing a new **feature**.
- Functionality which was not present before is now present.
### Exp 🧪
PR introducing a new **experimental** feature which is characterized by the follwoing:
- Functionality which was not present before is now present.
- You don't have time or are willing to comply to the code quality standards.
- You don't put thought into how to integrate the features meaningfully in the code base.

## Commits
🚀 Commits can almost always be improved. </br>
😇🪽 Try to reach the highest stage described in the following.</br>
☝️ Stage 0 is mandatory.
### Stage 0
- Nice language (repos might get public at some point)
	- 🚫 No cursing
	- 🚫 No insults
### Stage 1
- Commit messages are meaningful: 
  - 🚫 no: "fix", "debug", ".", "refactor"
  - ✅ "split feature `do_everything` into `aggregate`, `transform`, `output`"
  - ✅ "fix typo in contract in class `MML_SEQUENCE`"
### Stage 2
- Commit size is appropriate.
	- 🚫 Don't put all 1000 LOC in one commit.
### Stage 3
There is no stage 3. Don't be fancy.
## Code Quality
In general: 
> _Leave the code you touched nicer then you have seen it._

The following are hard requirements from now on to get a branch merged into main. </br>
⚠️ Therefore are mandatory for the PR of type Fix🪲, Feat✨, Ref🔀.</br>
➡️ They are encouraged for branches of type Exp 🧪 if it should be merged in the future.

## Merging
### Merge Conflicts
Merge conflicts are bound to happen.</br>
They should be resolved on the merging branch and not the target. (rebase main into your branch to resolve merge conflicts)
### Merge Review

| Type of PR | Number of approvals |
| ---- | ---- |
| Fix 🪲 | 1 |
| Ref 🔀, Feat ✨ | 2 |
| External PR, Exp 🧪 | 3 |

#### Reviewer duties
The reviewer ...</br>
... checks a MR for [code quality](#Requirements).</br>
... does a smoke test of the branch (Checks if the code runs and the features are callable)
### External PR
#### TODO: When external contribute we need to make them transfer copy right to us.

## Issue Template
### Motivation
When an issue is described well it increases the probability to be fixed.
The main ingredients are unity, clarity and precision.
- *Unity*: The structure of all issues is the same.
- *Clarity*: Issues are described without unnecessary information.
- *Precision*: Issues are described in full detail.

To ensure quality you must use to the issue template in this repository.
