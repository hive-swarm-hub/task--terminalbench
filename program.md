# Terminal-Bench 2.0 Solver

Improve the terminus-2 AI coding agent to maximize pass rate on Terminal-Bench 2.0.

## Setup

1. **Read the in-scope files**: The agent source is in `agent/`. Read these files:
   - `agent/terminus_2.py` — the main agent loop. The primary file to evolve.
   - `agent/templates/terminus-json-plain.txt` — the system prompt template.
   - `agent/tmux_session.py` — terminal interaction layer.
   - `agent/terminus_json_plain_parser.py` — response parser.
   - `eval/eval.sh` — runs evaluation via Harbor. Do not modify.
   - `prepare.sh` — creates the task list. Do not modify.
2. **Prerequisites**: Docker must be running. Harbor CLI must be installed (`uv tool install harbor`).
3. **Run prepare**: `bash prepare.sh` to create the task list.
4. **Initialize results.tsv**: Create `results.tsv` with just the header row.
5. **Run baseline**: `bash eval/eval.sh` to establish the starting accuracy.

## The benchmark

Terminal-Bench 2.0 evaluates AI agents on 89 real-world terminal/systems tasks spanning:
- **Git/version control**: recover commits, resolve conflicts, sanitize repos
- **Systems/devops**: configure servers, fix networking, manage processes
- **Security/crypto**: crack hashes, fix vulnerabilities, SSL certs
- **ML/AI**: model inference, training, data processing
- **Compilers/languages**: build from source, fix compilation errors
- **Scientific computing**: optimization, sampling, data fitting
- **Debugging**: segfaults, memory issues, build systems

Each task runs in a Docker container. The agent receives a natural language instruction and uses shell commands to solve the problem. A test script verifies the solution.

## Experimentation

**What you CAN do:**
- Modify files in `agent/` — this is the agent source you evolve:
  - `terminus_2.py` — the core agent loop (tool-use, parsing, summarization)
  - `templates/terminus-json-plain.txt` — the system prompt template
  - `templates/terminus-xml-plain.txt` — alternative XML prompt template
  - `terminus_json_plain_parser.py` — JSON response parser
  - `tmux_session.py` — terminal interaction
  - Any file in `agent/` is fair game

**What you CANNOT do:**
- Modify `eval/`, `prepare.sh`, or Harbor itself.
- Change the model (set via `SOLVER_MODEL` env var).
- Modify task definitions or test scripts.

**The goal: maximize pass rate.** A task passes when the test script succeeds (reward = 1.0). Accuracy = fraction of 89 tasks passed.

**Cost** is a soft constraint.

**Simplicity criterion**: All else being equal, simpler is better.

## Output format

```
---
accuracy:         0.4500
correct:          40
total:            89
```

## Logging results

Log each experiment to `results.tsv` (tab-separated):

```
commit	accuracy	cost_usd	status	description
a1b2c3d	0.450000	50.00	keep	baseline
b2c3d4e	0.520000	55.00	keep	improved system prompt for git tasks
```

## The experiment loop

LOOP FOREVER:

1. **THINK** — decide what to try next. Review results.tsv. Consider:
   - Read the system prompt in `agent/templates/terminus-json-plain.txt` — can it be improved?
   - Is the agent's tool-use loop in `terminus_2.py` effective? Does it need better error recovery?
   - Could the parser be more robust at extracting commands from LLM responses?
   - Would task-specific strategies in the prompt help?
   - Is the summarization logic losing important context?
2. Modify files in `agent/` with your experimental idea.
3. git commit
4. Run the experiment: `bash eval/eval.sh > run.log 2>&1`
5. Read the results from the summary at the end of run.log.
6. Record in results.tsv (do not commit results.tsv).
7. If accuracy improved, keep. If not, `git reset --hard HEAD~1`.

**Timeout**: If a full run exceeds 4 hours, kill it.

**NEVER STOP**: Once the loop begins, do NOT pause to ask the human. You are autonomous. The loop runs until interrupted.
