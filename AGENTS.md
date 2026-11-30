# Git Commit Guidelines

Use **Gitmoji** for every Git commit. Follow these rules strictly.

## Commit rules

- Write all commit messages in English.
- Always use the present simple tense with imperative verbs (e.g., `add`, `fix`, `update`, `remove`, `improve`).
- Keep messages clear, concise, and descriptive.
- Always start commit messages with the most appropriate Gitmoji.
- Create separate commits for each independent logical change or task.
- Never group unrelated changes into a single commit.
- Group files together only when they belong to the same logical task.
- Avoid unnecessary commits and vague descriptions.
- Review changes before committing and ensure each commit has a single, clear purpose.
- Never commit unrelated user changes.

## Gitmoji reference

| Emoji | Purpose | Example |
|---|---|---|
| ✨ | Add new features | `✨ add user authentication` |
| 🐛 | Fix bugs | `🐛 fix login validation` |
| 💄 | Improve UI and styles | `💄 update navbar styles` |
| ♻️ | Refactor code | `♻️ refactor API services` |
| ⚡ | Improve performance | `⚡ optimize database queries` |
| 🔥 | Remove code or files | `🔥 remove unused components` |
| 📝 | Update documentation | `📝 update API documentation` |
| ✅ | Add or update tests | `✅ add authentication tests` |
| 🔒 | Fix security issues | `🔒 secure authentication routes` |
| 🚀 | Deploy or release | `🚀 deploy application` |
| 🔧 | Update configuration | `🔧 update ESLint configuration` |
| 📦 | Manage dependencies | `📦 update project dependencies` |
| 🚚 | Move or rename files | `🚚 move shared components` |
| 🏗️ | Change project architecture | `🏗️ restructure application modules` |
| 🧑💻 | Improve developer experience | `🧑💻 improve development workflow` |

## Commit format

`<gitmoji> <imperative description>`

## Examples of correct commits

```text
✨ add user registration endpoint
✅ add registration validation tests
🐛 fix duplicate email handling
♻️ refactor authentication service
📝 update authentication documentation
```

## Important

Before creating commits:
1. Inspect all modified files.
2. Identify independent logical changes.
3. Separate changes into focused commits.
4. Select the most appropriate Gitmoji for each commit.
5. Write concise descriptions using imperative verbs in the present tense.
6. Verify that each commit contains only related changes.

**Goal:** Maintain a clean, consistent, readable Git history with small, atomic, and meaningful commits.

## Branching & Release Workflow

Follow these branch management rules strictly on every task:

- **Default Branch (`development`)**: `development` is the default integration branch for all ongoing work.
- **Protected Release Branch (`main`)**: `main` is strictly reserved for version releases. Never commit directly to `main` and never merge task branches into `main`. Only merge `development` into `main` when cutting a new version release, using an explicit merge commit (`--no-ff`) that includes the version number in the commit message (e.g., `🚀 release v1.0.0`).
- **Task Branches Required**: For any task requested by the user, first switch to `development` and pull the latest changes (`git checkout development` and `git pull --ff-only origin development`), then create a dedicated branch off `development` (e.g., `feat/<name>`, `fix/<name>`, `improve/<name>`, `chores/<name>`, `docs/<name>`) before modifying files.
- **Merge Only When Instructed**: Keep work on the task branch until it is finished and the user explicitly instructs to merge it into `development`.
- **Delete Merged Branches Immediately**: Whenever any branch is merged, always delete it immediately afterward—both locally (`git branch -d <branch>`) and on the remote (`git push origin --delete <branch>` if it was pushed to `origin`).

## Documentation Guidelines

- Keep the README.md clear, concise, and useful.
- Update the README whenever changes affect setup, configuration, features, usage, or project structure.
- Avoid unnecessary emojis. Use them sparingly, only when they improve readability.
- Do not add filler, redundant explanations, or marketing language.
- Prioritize practical information, clear instructions, and relevant examples.
- Keep documentation accurate and aligned with the current implementation.
- Remove outdated or irrelevant information.
- Use clear headings and a logical structure.
- Every section must provide useful information to the reader.

## Project Documentation

Documentation files can be reviewed and updated whenever necessary to keep them aligned with the actual implementation. Consult these documents whenever they are relevant to the task and avoid unnecessary changes or duplicated information.

- `README.md`: Main project documentation, covering its purpose, features, setup, installation, and usage.
- `docs/GIT_WORKFLOW.md`: Branching model (`development` default branch, `main` release protection, task branch lifecycle, and post-merge cleanup).
- `docs/ERROR_CODES.md`: Diagnostic error code catalog (`HTS-*`) and developer lookup reference for tester reports.
- `docs/TECHNICAL_REQUIREMENTS.md`: Technical inventory of dependencies, versions, SDKs, development tools, and environment requirements.
- `docs/PROJECT_STRUCTURE.md`: Reference for the project's directory organization, modules, and their responsibilities.
- `docs/THEME_GUIDELINES.md`: Guidelines defining how existing semantic theme variables should be applied to different UI elements and interaction states.




