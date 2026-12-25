# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- Issue templates (bug report, feature request) and a pull request template under `.github/`.
- Dependabot coverage for the `docs/` Julia environment.
- A working citation page in the docs, backed by the root `CITATION.bib` (also powers GitHub's "Cite this repository" button).

### Fixed

- Documentation workflow no longer attempts deployment on pull requests, so docs builds stay green without `DOCUMENTER_KEY`.
- Added the `year` field required by GitHub to `CITATION.bib`, so the "Cite this repository" button renders the `@software` entry.

### Changed

- Repository cleanup: stopped tracking `Manifest.toml` files, removed the benchmark workflow that referenced a missing `benchmark/` directory, and added a `.gitignore`.
- Documentation reorganized: the index lists every section, and the former internal docs page was distributed into the Internals, API, Extensions, Physics, and Coding Standards pages.
- Added `ROADMAP.md` with the project scope and a date-free phased plan.
