# agent-skills

Personal agent skills. Each skill is a folder under `skills/` with a `SKILL.md`, following the [Agent Skills](https://agentskills.io) format.

## Install

**Global** installs a skill for every project on your machine. **Project** installs it into one repository only.

### Recommended: clone and link

Clone the repo once and symlink its skills into each tool's skills folder. The links point at the clone, so a `git pull` updates every tool at once.

```bash
git clone https://github.com/jbfenton/agent-skills.git ~/agent-skills
cd ~/agent-skills
./scripts/link-skills.sh                    # global, every tool
./scripts/link-skills.sh --project <path>   # one project, every tool
```

Add `--agent <name>` (repeatable) to link only some tools, e.g. `--agent claude-code --agent codex`.

| Tool | `--agent` value | Project folder | Global folder |
|---|---|---|---|
| Claude Code | `claude-code` | `.claude/skills/` | `~/.claude/skills/` |
| OpenCode | `opencode` | `.agents/skills/` | `~/.config/opencode/skills/` |
| Codex | `codex` | `.agents/skills/` | `~/.agents/skills/` |
| Cursor | `cursor` | `.agents/skills/` | `~/.cursor/skills/` |
| Antigravity | `antigravity` | `.agents/skills/` | `~/.gemini/config/skills/` |

- **Re-running is safe:** the script refreshes existing links, never overwrites a real folder, and removes links to skills deleted from the repo.
- **Project links:** in a project, add `.claude/skills/` and `.agents/skills/` to that project's `.gitignore` if the links shouldn't be committed. They point at a path on your machine.

### Alternatives: installed copies

These routes install a **copy**. Nothing changes until you run an update, but you don't need a clone.

**Skills CLI.** Use the `--agent` value from the table with `-a`. Add `-g` for global, or run from the project root for a project install:

```bash
npx skills add jbfenton/agent-skills -g -a claude-code opencode codex cursor antigravity
```

A project install also writes `skills-lock.json`. Commit it so collaborators can restore the skills with `npx skills install`.

**Claude Code plugin:**

```bash
claude plugin marketplace add jbfenton/agent-skills
claude plugin install agent-skills@agent-skills --scope user      # or --scope project
```

## Updating

| Installed with | Update with |
|---|---|
| Clone and link | `./scripts/link-skills.sh --pull` (add the same `--project` / `--agent` options you installed with). This pulls the repo and refreshes the links, so new skills appear and deleted ones go. For changes to existing skills, a plain `git pull` is enough. |
| Skills CLI | `npx skills update -g` (global) or `npx skills update -p` (this project) |
| Claude Code plugin | `claude plugin marketplace update agent-skills`, then `claude plugin update agent-skills@agent-skills` |

## Adding a skill

Skill names follow `jbf-<area>-<name>`, so they sort together and don't clash with skills installed from elsewhere:

| Area | Prefix | Covers |
|---|---|---|
| Frontend | `jbf-ui-` | Web UI: direction, tokens, components, data, performance, layout, motion, audit, dashboards |
| Mobile | `jbf-mobile-` | React Native and Expo apps |
| APIs | `jbf-api-` | HTTP API contracts, services in Node, FastAPI and .NET, and MCP servers |
| Architecture | `jbf-arch-` | Modules and boundaries, service communication and sagas, event sourcing and CQRS |
| Auth | `jbf-auth-` | Sign-in, sessions and tokens; permissions and tenant isolation |
| Databases | `jbf-db-` | Relational schemas, migrations and query performance |
| Docs | `jbf-docs-` | Documents for people: writing, keeping them in sync with code, releases |
| Payments | `jbf-pay-` | Checkout, webhooks, subscriptions and PCI scope with Stripe or PayPal |
| Privacy | `jbf-privacy-` | Personal data: mapping, minimising, consent, access and deletion requests |

Later areas (more of backend, infrastructure) get their own prefix in the same shape.

1. Create `skills/jbf-<area>-<name>/SKILL.md` with `name` (the same as the folder) and `description` frontmatter.
2. Add `./skills/<name>` to `plugins[0].skills` in `.claude-plugin/marketplace.json`.
3. Run `./scripts/link-skills.sh` so the new skill is linked into every tool.
