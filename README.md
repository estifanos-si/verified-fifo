# Verified two-entry hardware FIFO

A producer sends bytes to a consumer through a two-entry queue. The specification is provided below, which is inturn turned into a clocked assertion, used a model checker to find an error, repaired the hardware, and proved that it presents bytes in order. `fifo_bug.sv` contains a bug (lines 27 - 30), the counterexample found by bounded model checking is in the folder `counterexample/` which contains a simulation file vcd and an explanation.

## Specification

The circuit samples the signals at each rising edge of one clock.

| Signal                  | Meaning                                             |
| ----------------------- | --------------------------------------------------- |
| `in_valid`, `in_data`   | The producer is offering the byte on `in_data`.     |
| `in_ready`              | The FIFO has room to accept that byte.              |
| `out_valid`, `out_data` | The FIFO is offering its oldest byte on `out_data`. |
| `out_ready`             | The consumer is ready to take the offered byte.     |

An input transfer occurs if `in_valid && in_ready` at the edge. An output transfer occurs if `out_valid && out_ready` at the edge. An offered output byte stays available until it is taken or reset clears the queue.

For this design, a full queue declines input for that edge, even if the consumer takes a byte on the same edge. An empty queue can accept a byte, which becomes available on the following cycle. With one item, the queue can deliver that item and accept its replacement on the same edge. The producer and consumer can also wait for arbitrarily many cycles.

Reset is active high. While it is high, both `in_ready` and `out_valid` are low. A rising edge with reset high clears the queue. The value of `out_data` matters only when `out_valid` is high. The formal environment requires reset on the first edge and allows it again at any later edge.

## Run

If SymbiYosys, Yosys and Z3 are already on your path, run the two checks below. For a fresh Linux setup with Python 3 and pip, the following commands install the versions used for this project into a local environment.

```sh
python3 -m venv .venv
. .venv/bin/activate
python -m pip install yowasp-yosys==0.71.0.0.post1285 z3-solver==5.4.1.0
```

```sh
sh run.sh bmc-bug
sh run.sh bmc
sh run.sh cover
sh run.sh pdr
```

`bmc` and `bmc-bug` checks eight sampled steps. `bmc-bug` uses `fifo_bg.sv` the circuit with the bug, while `bmc` uses `fifo_fixed.sv` the corrected circuit. `cover` asks for witness traces for a blocked input offer at full capacity and simultaneous input and output transfers. Both tasks should report `PASS`. Each run replaces the generated results folder for that task. `pdr` does Property Directed Reachability and proves the whole fifo correct.

## Files

`fifo_fixed.sv` is the hardware with the fixed bugs. `formal.svh` is the harness that declares the environment and properties. `fifo.sby` selects the proof task and solver. Read the two reset assertions in the harness before editing `exercise.svh`. That file already sits inside a rising-edge block.
