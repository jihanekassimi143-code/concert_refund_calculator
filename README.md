# concert_refund_calculator

### Main Idea
This calculator estimates your concert refund based on four inputs: ticket price, days remaining before the event, attendee age, and refund method (`cash` or `card`).

* **Base refund rates:**
  * More than 30 days left: 80%
  * 15 to 30 days left: 50%
  * 8 to 14 days left: 20%
  * Fewer than 8 days left: 0%
* **Age adjustments (on eligible refunds):**
  * Under 18: +5% bonus and $0.00 processing fee
  * 60 and older: +10% bonus (final rate capped at 100%)
* **Payment methods & rounding:**
  * Card: $2.50 processing fee
  * Cash: $4.00 processing fee, final refund rounded down (`floor`) to the nearest whole dollar
* **Validation:** Negative ticket prices or days left, ages outside 0–120, or refund methods other than `cash`/`card` stop the calculation and exit with a non-zero status. If a processing fee exceeds the gross refund, the final refund is clamped to $0.00.

### `.gitignore` Explanation
* **What it does:** Tells Git which generated files, temporary artifacts, and OS/editor clutter to leave out of commits so the repository stays clean.
* **What it ignores here:** Compiled binaries (such as `concert_refund` and `concert_refund.exe`), object files (`*.o`), and local editor or OS files.
* **Why it matters for DevOps:** Prevents machine-specific build outputs from polluting Git history or conflicting across Windows, WSL, Linux, and CI/CD runners—source files (`concert_refund.c`, `test.sh`, `Dockerfile`, `README.md`) stay tracked while build artifacts get generated fresh during compilation or container builds.

### `test.sh` Explanation
Instead of typing inputs by hand and checking the terminal output yourself every time you change your C code, `test.sh` automates testing the compiled `./concert_refund` binary across valid, boundary, and invalid cases:

1. **Runs test cases via `run_pass` and `run_fail`:** Pipes simulated inputs into `./concert_refund` and verifies the exit code (`0` for valid inputs, non-zero for invalid inputs).
2. **Checks output with `assert_contains`:** Confirms the printed refund rate, processing fee, and final refund match expected values.
3. **Stops on failure:** If any check fails, it prints `FAIL [<test_name>]` along with the actual output and exits immediately so you know what to fix.
4. **Finishes cleanly:** When every test passes, it prints `All tests passed!`.

### Docker
* **Containerized Environment:** Uses the `gcc:latest` Linux base image so compilation and testing run consistently across Windows, WSL, Linux, and CI pipelines.
* **Automated Setup:** Copies `concert_refund.c` and `test.sh` into `/app`, strips Windows `\r` line endings from `test.sh`, marks `test.sh` executable, and compiles `concert_refund.c` with `-lm`.
* **Build & Test Execution:**
  ```cmd
  docker build -t concert-refund .
  docker run --rm concert-refund
### Run the web server and web tests

```sh
PORT=8080 REFUND_BIN=./concert_refund python3 server.py
```

In a second terminal:

```sh
./test-web.sh
```

Open `http://localhost:8080` to use the UI.

## Repository Layout

- `concert_refund.c`: C implementation of refund tiers, age bonuses, fees, rounding, and validation.
- `server.py`: Python HTTP server exposing `/health`, `/`, and `/calculate`.
- `index.html`: Concert-themed web UI with presets, parsed KPI output, and refund rules.
- `test.sh` and `test-web.sh`: Automated CLI and web integration test suites.
- `Dockerfile`, `Job.yaml`, and `CronJob.yaml`: Container build and Kubernetes batch/scheduled manifests.
- `.github/workflows/ci.yml` and `ci-website.yml`: GitHub Actions CI workflows.
- `.gitignore`: Excludes compiled binaries, object files, and local editor/OS artifacts.

## `.gitignore` Explanation

- What it does: Tells Git which generated files and OS/editor clutter to leave out of commits.
- What it ignores here: Compiled binaries (`concert_refund`, `concert_refund.exe`), object files (`*.o`), and local editor/OS files.
- Why it matters for DevOps: Keeps source files tracked while build outputs are generated cleanly in containers and CI.

## `test.sh` and `test-web.sh`

- `test.sh` runs `run_pass`, `run_fail`, and `assert_contains` against `./concert_refund`, stopping on the first failure and printing `All tests passed!` when green.
- `test-web.sh` builds the binary if needed, starts `server.py`, checks `/health`, `/`, and `POST /calculate`, and cleans up on exit.

## Docker and Kubernetes

- Docker compiles `concert_refund.c` with `-lm` and prepares `test.sh` inside a Linux container (`docker build -t concert-refund .` and `docker run --rm concert-refund`).
- Kubernetes uses `Job.yaml` for one-off runs and `CronJob.yaml` for scheduled runs (`kubectl apply -f Job.yaml` and `kubectl apply -f CronJob.yaml`).

## AI Usage and Acknowledgements

Course concepts and project structure follow the Software Development and Operations guidelines and template repository. For parts outside what we were explicitly taught in class, AI assistance was used for drafting and debugging, and all changes were reviewed and verified locally and in GitHub Actions.
Course concepts and project structure follow the Software Development and Operations guidelines and template repository. For parts outside what we were explicitly taught in class, AI assistance was used for drafting and debugging, and all changes were reviewed and verified locally and in GitHub Actions.
