#!/usr/bin/env bash
# =============================================================================
# link-skills.sh: make this repo's skills available to your AI coding tools
# =============================================================================
#
# A NOTE ON WHY THIS FILE HAS SO MANY COMMENTS
#
# Running a script from the internet means trusting it. This file is heavily
# commented on purpose, so that anyone, including people who don't write shell
# scripts, can read it line by line and confirm it does only what it says.
#
# What this script DOES:
#   - Creates shortcuts (symbolic links, "symlinks") inside the skills folders
#     your AI tools already read, pointing back at the skills in this repo.
#   - Creates those skills folders if they don't exist yet.
#   - Removes shortcuts that IT made earlier, once the skill they point to has
#     been deleted from this repo.
#   - Runs `git pull` on this repo, but only if you pass --pull.
#
# What this script NEVER does:
#   - It never deletes or overwrites a real file or folder. If something other
#     than a shortcut is already in the way, it skips it and tells you.
#   - It never replaces or removes a shortcut that points anywhere other than
#     this repo, such as one made by another installer. It skips it instead.
#   - It never downloads anything, apart from the optional `git pull`.
#   - It never runs anything it gets from a skill, never asks for passwords,
#     never uses `sudo`, and never touches anything outside the folders listed
#     in the folder table below.
#
# A shortcut is like a signpost: deleting one removes only the signpost, never
# the skill it points to. To undo everything this script did, delete the
# shortcuts it lists as "link" in its output.
#
# USAGE
#   ./scripts/link-skills.sh                      # global: every tool
#   ./scripts/link-skills.sh --project <path>     # one project: every tool
#   ./scripts/link-skills.sh --agent codex ...    # only some tools (repeatable)
#   ./scripts/link-skills.sh --pull               # update this repo first
# =============================================================================


# Stop at the first error, instead of carrying on in an unexpected state:
#   -e           stop if any command fails
#   -u           stop if we use a variable that was never set (catches typos)
#   -o pipefail  count a failure anywhere in a chain of commands as a failure
set -euo pipefail



# --- Settings ----------------------------------------------------------------

# Work out where this repo lives on disk. "$0" is this script's own path, and
# "dirname" strips the file name to get its folder (scripts/). "/.." goes up one
# level to the repo root, and "pwd" prints that as a full, absolute path.
repo="$(cd "$(dirname "$0")/.." && pwd)"

# The AI tools this script knows how to link skills into.
all_agents="claude-code opencode codex cursor antigravity"

# Values the command-line options can change. They start out empty and are
# filled in by parse_args below.
project=""   # set by --project: the project folder to link into
agents=""    # set by --agent: which tools to link (empty means all of them)
pull=""      # set by --pull: whether to update this repo before linking


# =============================================================================
# Functions
#
# Each function below does one small job. Nothing happens when they're
# defined; they only run when "main", at the very bottom, calls them.
# =============================================================================


# Print a short explanation of the options. "cat <<'HELP'" prints every line up
# to the closing HELP exactly as written.
show_help() {
  cat <<'HELP'
Link this repo's skills into your AI coding tools' skills folders.

  ./scripts/link-skills.sh                      global: every tool
  ./scripts/link-skills.sh --project <path>     one project: every tool
  ./scripts/link-skills.sh --agent <name>       only some tools (repeatable)
  ./scripts/link-skills.sh --pull               git pull this repo first

Tools: claude-code, opencode, codex, cursor, antigravity
Safe to re-run. Real files and folders are never overwritten.
HELP
}


# Print an error message and stop. ">&2" sends the message to the error stream
# rather than normal output; "exit 2" stops with a "wrong usage" error code.
fail() {
  echo "$1" >&2
  exit 2
}


# Stop with a one-line reminder of correct usage.
usage() {
  fail "usage: $0 [--project <path>] [--agent <name>]... [--pull]"
}


# Succeed if the given name ("$1") is one of the tools we know. Used to reject
# typos in --agent before anything is changed.
is_known_agent() {
  case " $all_agents " in
    *" $1 "*) return 0 ;;   # found in the list
    *)        return 1 ;;   # not found
  esac
}


# Handle --project: check that the given path ("$1") is an existing folder,
# then store it as a full path so later steps can't misread it. "-z" checks
# whether the path is missing and "-d" checks it's a directory.
set_project() {
  if [ -z "$1" ] || [ ! -d "$1" ]; then
    fail "not a directory: $1"
  fi
  project="$(cd "$1" && pwd)"
}


# Handle --agent: check that the given name ("$1") is a tool we know, then add
# it to the list of tools to link. A missing name shows the usage reminder.
add_agent() {
  [ -n "$1" ] || usage
  is_known_agent "$1" || fail "unknown agent: $1 (choose from: $all_agents)"
  agents="$agents $1"
}


# Read the command-line options and store them in the settings above.
# "$@" is every option the script was given.
parse_args() {
  # "$#" is the number of options still unread. Keep going until none are left.
  while [ $# -gt 0 ]; do
    # "$1" is the current option. Compare it against each option we accept.
    case "$1" in

      --project)
        set_project "${2:-}"   # check and store the project folder
        shift 2                # we used two words (--project and its path)
        ;;

      --agent)
        add_agent "${2:-}"     # check and add one tool to link
        shift 2                # we used two words (--agent and its name)
        ;;

      --pull)
        pull=1    # remember to update the repo before linking
        shift     # we used one word, so skip it
        ;;

      -h|--help)
        show_help
        exit 0    # stop after showing help; change nothing
        ;;

      *)
        usage     # anything we don't recognise: show usage and stop
        ;;
    esac
  done

  # If no --agent was given, link every tool we know about.
  agents="${agents:-$all_agents}"
}


# Update this repo from GitHub. "git -C <folder>" runs git inside this repo, and
# "--ff-only" means: only update if it's a plain fast-forward. If your local
# copy has diverged from GitHub, git stops rather than merging anything, and
# because of "set -e" at the top this script stops too, changing nothing.
pull_repo() {
  echo "== git pull ($repo)"
  git -C "$repo" pull --ff-only
}


# Given a tool name ("$1"), print the folder that tool reads skills from. These
# are the same folders the official `npx skills add` installer uses.
#
#   Tool          Project install            Global install
#   claude-code   <project>/.claude/skills   ~/.claude/skills
#   opencode      <project>/.agents/skills   ~/.config/opencode/skills
#   codex         <project>/.agents/skills   ~/.agents/skills
#   cursor        <project>/.agents/skills   ~/.cursor/skills
#   antigravity   <project>/.agents/skills   ~/.gemini/config/skills
#
# "$HOME" is your home folder (e.g. /Users/you). "${XDG_CONFIG_HOME:-...}"
# respects a custom config location if you've set one, and otherwise uses
# ~/.config.
skills_folder_for() {
  if [ -n "$project" ]; then
    case "$1" in
      claude-code) echo "$project/.claude/skills" ;;
      *)           echo "$project/.agents/skills" ;;
    esac
  else
    case "$1" in
      claude-code) echo "$HOME/.claude/skills" ;;
      opencode)    echo "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills" ;;
      codex)       echo "$HOME/.agents/skills" ;;
      cursor)      echo "$HOME/.cursor/skills" ;;
      antigravity) echo "$HOME/.gemini/config/skills" ;;
    esac
  fi
}


# Print the list of folders to link into, one per line. Several tools can share
# a folder (in a project, four of them use .agents/skills), so each folder is
# listed only once.
target_folders() {
  local seen="" a f
  for a in $agents; do
    f="$(skills_folder_for "$a")"
    case " $seen " in
      *" $f "*) ;;                          # already listed: skip it
      *) seen="$seen $f"; echo "$f" ;;      # new: list it
    esac
  done
}


# Succeed if the shortcut "$1" points into this repo's skills/ folder, meaning
# this script made it. "readlink" shows where a shortcut points.
points_into_repo() {
  case "$(readlink "$1")" in
    "$repo"/skills/*) return 0 ;;
    *)                return 1 ;;
  esac
}


# Link one skill ("$1", the skill's folder in this repo) into one tools folder
# ("$2"). Creates or refreshes the shortcut, but never replaces a real folder.
link_skill() {
  local dir="$1" target="$2"
  local name link
  name="$(basename "$dir")"      # the skill's name, e.g. visual-direction
  link="$target/$name"           # where its shortcut goes

  # SAFETY CHECK 1: if something already exists there and it's NOT a shortcut
  # (a real folder you installed some other way, say), leave it untouched.
  # "-e" means "exists" and "-L" means "is a shortcut".
  if [ -e "$link" ] && [ ! -L "$link" ]; then
    echo "skip  $name: $link exists and is not a symlink" >&2
    return 0
  fi

  # SAFETY CHECK 2: if a shortcut is already there but points somewhere other
  # than this repo (another installer's shortcut, say), leave it untouched too.
  # Only shortcuts into this repo's skills/ folder are ever replaced.
  if [ -L "$link" ] && ! points_into_repo "$link"; then
    echo "skip  $name: $link is a symlink to $(readlink "$link"), not this repo" >&2
    return 0
  fi

  # Create (or refresh) the shortcut. "ln -s" makes a shortcut. "-f" replaces
  # an old shortcut of the same name; the check above has already ruled out
  # real folders. "-n" makes sure we replace the shortcut itself rather than
  # writing inside the folder it points to.
  ln -sfn "$dir" "$link"
  echo "link  $name"
}


# Link every skill in this repo into one tools folder ("$1").
link_all_skills() {
  local target="$1" dir
  # Look at every folder inside this repo's skills/ folder. Each one is a skill.
  for dir in "$repo"/skills/*/; do
    # A real skill has a SKILL.md file. Skip anything that doesn't.
    [ -f "$dir/SKILL.md" ] || continue
    # "${dir%/}" is the folder path without its trailing slash.
    link_skill "${dir%/}" "$target"
  done
}


# Remove shortcuts in one tools folder ("$1") that point at skills which have
# since been deleted from this repo. Only touches shortcuts this script made.
prune_dead_links() {
  local target="$1" link
  for link in "$target"/*; do

    # Only consider shortcuts. Real files and folders are never touched.
    [ -L "$link" ] || continue

    # Only shortcuts pointing into this repo's skills/ folder (ones this
    # script made) are considered.
    points_into_repo "$link" || continue

    # "-e" follows the shortcut. If what it points to is gone, the shortcut is
    # broken, so "rm" removes the shortcut only, never anything else.
    if [ ! -e "$link" ]; then
      rm "$link"
      echo "prune $(basename "$link")"
    fi
  done
}


# Bring one tools folder ("$1") up to date: create it if needed, link every
# skill into it, then tidy away shortcuts to deleted skills.
sync_folder() {
  local target="$1"
  # "-p" means: don't complain if it already exists, and create any missing
  # parent folders.
  mkdir -p "$target"
  echo "== $target"
  link_all_skills "$target"
  prune_dead_links "$target"
}


# =============================================================================
# Main: the whole script, in order
# =============================================================================

main() {
  parse_args "$@"                     # 1. read the options

  if [ -n "$pull" ]; then             # 2. update the repo, if --pull was given
    pull_repo
  fi

  local target                        # 3. sync every chosen tools folder
  while IFS= read -r target; do
    sync_folder "$target"
  done < <(target_folders)
}

# Run main, passing along every option the script was given.
main "$@"
