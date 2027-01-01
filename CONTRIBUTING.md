# Contributing

Thanks for helping. This app moves a real machine, so safety comes before
features and looks.

1. Install the Flutter version named in the [README](README.md).
2. Run `flutter pub get`, then `flutter test`.
3. Make a small change with a test that fails without it.
4. Before you commit, run

   ```bash
   dart format . && flutter analyze && flutter test && tool/check_repo.sh
   ```

5. Use [Conventional Commits](https://www.conventionalcommits.org) in English
   and add a line to [CHANGELOG.md](CHANGELOG.md).

## Rules

- The safety rules SAFE-1 to SAFE-10 in
  [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) must hold. Tests name them.
- Never change a fixed protocol value to make a test green. See
  [docs/PROTOCOL.md](docs/PROTOCOL.md).
- No test may send packets to a real robot. Tests bind to `127.0.0.1`.
- Texts for users live in `lib/l10n/*.arb`, in German and English.
- No sounds, graphics, logos, fonts or names of the game the robot comes from.
  Write "robot". `tool/check_repo.sh` checks this.
- Golden images are made on macOS: `flutter test --update-goldens`.
  Local runs compare exactly. The CI accepts up to 0.5 % different pixels,
  because other macOS versions smooth letters slightly differently.
- Your contribution is published under the [MIT licence](LICENSE).
