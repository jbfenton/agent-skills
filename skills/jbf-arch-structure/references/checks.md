# Checks

## Boundary check

1. Run the boundary tool through the project's lint or test command, not only by hand, so CI runs it too.
2. Prove it's **red**: add a forbidden import (a domain file importing the ORM, one module importing another's internals), run the check, confirm it fails with a message naming the rule, then remove the import and confirm it passes.
3. Run the cycle check (dependency-cruiser's circular rule, import-linter's acyclic contracts, the compiler for .NET project references). Report each cycle with the files involved.

## Tests

- The project's test suite passes after each reorganising step.
- Domain and use-case tests run without a database, server or network where the module has a core.

## Review list

- Modules follow business capabilities; the module map is written down (README, a doc, or the boundary config itself).
- Each module has a small public surface; no imports of another module's internals.
- Each table has one owning module; no module reads or writes another's tables directly.
- No dependency cycles between modules.
- Business rules aren't in HTTP handlers, ORM models or framework hooks where the module has real rules.
- The core imports no framework, ORM, HTTP or vendor SDK types; adapters translate.
- Every layer, port and interface has a need written next to it; single-implementation interfaces without a test double are flagged.
- `shared`/`common` holds no business logic.
- A boundary check encodes the map and fails the build on violations; known exceptions are listed with a plan.
- Services, if any, have their own data and don't need to deploy together; each split has a stated reason.
