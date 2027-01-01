# Contribute to Blood Island

## Report a bug

[Open an issue](https://github.com/dyeyyyccc/blood-island/issues/new). Include your macOS version, your Mac model, and what you did before the bug. A screenshot helps. Remove private project names first.

## Change the code

1. [Build from source](docs/guides.md#build-from-source).
2. Make a branch.
3. Run `blood check` and `blood test`.
4. Look at your change in the app: `./island --demo-sample`.
5. Open a pull request that says what changed and how you tested it.

For a large change, open an issue first so we can agree on it.

The [code map](docs/how-it-works.md#code-map) shows where things are. Tests sit next to the code in `*_tests.blood`. If you change the setup app, also run `macos/Setup/test.sh`.

Three tests check what happens when no AI tool is installed. They fail if your Mac has Claude Code, Codex or Gemini CLI. Run the tests with a short path to hide those tools:

```sh
PATH=/usr/bin:/bin "$(command -v blood)" test
```

## Rules

- Use invented data in `fixtures/` and screenshots. Never commit a real session log.
- Do not show a number the app cannot read. Say **unavailable**.
- Support Reduce Motion for every new animation.
- Update `docs/` in the same pull request when behaviour changes.

By contributing, you agree that your work is released under the [MIT license](LICENSE).
