# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A single-page team daily check-in webpage ("每日起床就吃掉那颗酸苹果" — Brian Tracy's "eat the frog/sour apple first" productivity concept). 5 fixed members (小黄/小白/小蓝/小绿/小红) tap a card to mark today's task done and optionally attach a screenshot. Everything lives client-side; there is no backend.

The repo name is `frog-checkin` and the original emoji was 🐸, but the current theme is the green apple (🍏). Don't "fix" this inconsistency — the rename happened intentionally (commit `f0c34e9`).

The UI is Chinese and is meant to stay Chinese. Do not translate strings to English when editing.

## Architecture

Everything is in `index.html` — HTML, CSS (in `<style>`), and JavaScript (in `<script>`) all inlined in one file. There is no build step, no bundler, no framework, no dependencies. Edit the file directly.

Key pieces inside `index.html`:
- `MEMBERS` constant (around line 348) — the fixed team roster. Order matters; it's the display order.
- `STORAGE_KEY = 'frog-checkin-data'` — single localStorage key holding all state.
- Data shape: `{ "YYYY-MM-DD": { "<memberName>": { time: "HH:MM", img: <dataURL>|null } } }`.
- `render()` is the single re-render entry point. After mutating data + `saveData()`, call `render()`.
- Screenshots are compressed in-browser before storage: scaled to max width 800px via `<canvas>`, then `toDataURL('image/jpeg', 0.75)`. Keep this pipeline if you touch image handling — the data URL goes straight into localStorage and quota matters.
- History list shows the most recent 10 days excluding today (`.slice(0, 10)`).
- Tapping an already-checked member opens a `confirm()` to cancel the check-in (not a re-upload).

## Deploying

Push to `main` → `.github/workflows/deploy.yml` publishes the repo root to GitHub Pages (`https://yunzhi6.github.io/frog-checkin/`). The workflow uploads the entire repo as the artifact (`path: '.'`), so any file at the root is served. The site is usually live ~30 seconds after the workflow finishes.

`一键更新.bat` is a Windows convenience script the owner uses to `git add . && git commit -m <msg> && git push` in one step. Don't rely on it from Claude — use git directly.

## Conventions

- No build, no tests, no linter. "Run" = open `index.html` in a browser, or push and wait for Pages.
- Keep everything in `index.html`. Don't split into separate JS/CSS files or introduce a framework/bundler unless explicitly asked — the one-file constraint is what makes the GitHub Pages deploy trivial.
- Commit messages in this repo are short and in Chinese (see `git log`). Match that style.
