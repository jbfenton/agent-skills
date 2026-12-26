---
name: jbf-arch-structure
description: Shapes a backend codebase into modules by business capability with small public surfaces, one-way dependencies and owned data, adds layers or ports only where they pay for themselves, enforces the rules with an import-boundary check that fails the build, and decides whether a module should become a separate service. Use when starting or reorganising a backend, untangling a big ball of mud or circular imports, introducing clean, hexagonal or DDD structure, setting up a modular monolith, deciding whether to split into microservices, or reviewing architecture.
---

# Structure

A codebase's structure is a set of **boundaries**: which code may depend on which, and which module owns which data. Good boundaries let someone change billing without reading orders. The rule this skill applies to every choice is **the simplest shape that fits**: a modular monolith with one database is the default, and each heavier pattern (layers, ports, separate services) comes in only when the agent can name the problem it solves in this project and say what it costs.

**The project wins.** Keep its layout, naming and patterns unless the user asks to change them; move toward clearer boundaries in steps, not a rewrite. Facts about a tool come from its docs; detect the installed versions.

Detailed module interfaces are a design question of their own; if the `codebase-design` skill is installed, use it for a module's interface. Decision records for the choices made here are `jbf-docs-write`.

## 1. Find what's already true

Read the folder layout, the entry points, the package manifests (workspaces, projects, solution files), a sample of imports, the database access code, and any lint or test rules about imports. List:

- the top-level modules or folders, and whether they're split by capability (orders, billing) or by technical kind (controllers, services, models)
- the dependency direction today: what imports what, any cycles, and modules that reach into another's internals or tables
- where business rules live: in handlers, in ORM models, in services, in a domain folder
- the external systems the code calls (payment, email, storage, other services) and how they're reached
- the deployables: one app, several services, workers, and what they share (database, packages)
- existing boundary checks: dependency-cruiser, eslint-plugin-boundaries, Nx tags, import-linter, .NET architecture tests

Then classify the request:

- **Design:** a new codebase or a new module. Steps 2–5.
- **Reorganise:** untangle existing code. Steps 2–5, moving in steps that keep the build and tests green after each.
- **Split:** whether to extract a module into a service. Step 2, then `references/splitting.md`, then steps 3–5 for what's decided.
- **Review:** run the review list in `references/checks.md` and report each finding as `<file>:<line> problem → fix`.

This step is done when the modules, the current dependency direction and the cycles are listed.

## 2. Map the modules

Follow `references/modules.md`. Write a **module map**: each module, the capability it owns, its public surface (the few functions, types or events others may use), the tables it owns, and which modules it may depend on. Dependencies form a graph with no cycles. Show the map to the user before moving code.

| Module | Owns | Public surface | Tables | May depend on |
|---|---|---|---|---|

## 3. Choose the inner shape per module

Follow `references/layers.md`. For each module, pick the least structure that holds its logic: a thin module of handlers and queries for CRUD; a domain core with ports for modules with real rules, external systems to fake in tests, or a likely swap. Write the need next to each layer or port added. Keep frameworks (HTTP, ORM, queue clients) at the edges of modules that have a core.

## 4. Build and enforce

Move or write the code to match the map. Add a boundary check from `references/boundaries.md` that encodes the map's "may depend on" column and each module's public surface, and wire it into the project's lint or test command so a forbidden import fails the build. When reorganising existing code, start the check with the current violations listed as known exceptions, then remove them one by one.

## 5. Check

Follow `references/checks.md`: run the boundary check and the cycle check, prove the check is **red** on a deliberately forbidden import (then remove it), and run the tests. Fix what fails and check again. Stop when everything passes, or after two fix rounds; then list what is still failing.

## Done

The final reply is the evidence. It contains:

- the branch, and the module map
- each layer, port or service split added, with the need it answers and its cost
- the boundary check: the tool, the rules, the command, its result, and the red run on a forbidden import
- known exceptions still allowed, if any, with a plan to remove them
- for a Split, the decision with its reasons and costs, as a recommendation for the user

A boundary that no check enforces isn't finished.
