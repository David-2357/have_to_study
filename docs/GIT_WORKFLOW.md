# Git Branching & Release Workflow

This document defines the branching model, branch protection rules, and merge lifecycle for **Have to Study**.

---

## 1. Branch Hierarchy

| Branch | Role | Direct Commits | Lifecycle |
|---|---|---|---|
| `main` | **Protected Production / Release branch** | **Prohibited** | Permanent. Updated **only** via versioned release merges from `development`. |
| `development` | **Default integration branch** | Avoid (use task branches) | Permanent. Base branch for all feature, bugfix, UI, and chore branches. |
| `<type>/<task-slug>` | **Task branches** (`feat/`, `fix/`, `improve/`, `chores/`, `docs/`) | Allowed (atomic Gitmoji commits) | Ephemeral. Created from `development`, merged back into `development` upon approval, and **immediately deleted**. |

---

## 2. Protection Rules for `main`

- **`main` represents released versions only.** Never branch tasks from `main`, never commit directly to `main`, and never merge task branches directly into `main`.
- **`development` → `main` merges happen exclusively when releasing a version.**
- Every release merge into `main` **must** create an explicit merge commit (`--no-ff`) whose message includes the **version number** following Gitmoji conventions:
  ```bash
  git checkout main
  git pull --ff-only origin main
  git merge --no-ff development -m "🚀 release v1.1.0"
  git tag -a v1.1.0 -m "v1.1.0"
  git push origin main --tags
  ```
- **Recommended GitHub Settings (`Settings → Branches`):**
  1. Set **`development`** as the **Default branch**.
  2. Add a Branch Protection Rule / Ruleset on **`main`**:
     - Restrict deletions and block force pushes.
     - Require pull requests (from `development`) before merging, or restrict direct pushes to release merges only.

---

## 3. Standard Task Lifecycle (Mandatory for Every Task)

1. **Start from an up-to-date `development` branch:**
   ```bash
   git checkout development
   git pull --ff-only origin development
   git checkout -b <type>/<concise-task-name>
   ```
2. **Implement & commit atomically** using the Gitmoji rules defined in `AGENTS.md`.
3. **Merge only upon explicit confirmation:** When the task is finished and approved to merge, integrate it into `development`:
   ```bash
   git checkout development
   git pull --ff-only origin development
   git merge <type>/<concise-task-name> -m "🔀 merge branch <type>/<concise-task-name> into development"
   git push origin development
   ```
4. **Always delete merged branches immediately (local & remote):**
   ```bash
   git branch -d <type>/<concise-task-name>
   git push origin --delete <type>/<concise-task-name>   # if pushed to origin
   ```
