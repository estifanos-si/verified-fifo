# Trace

## A blocked input overwrites the head of a full FIFO

The two-entry FIFO accepts `0x54` and then `0x00`. The consumer holds `out_ready` low throughout, so `0x54` must remain at the output. A blocked input at **30 ns** overwrites that byte. The first visible mismatch occurs at **40 ns**, when the FIFO offers `0x00` while the reference queue still expects `0x54`.

## Counterexample trace

Each row shows one sampled state from `trace.vcd`, starting after reset. An input transfers when `push = in_valid && in_ready`. A transfer in one row updates the queue shown in the next. The reference queue lists bytes oldest first. Its length agrees with the hardware `count` in every row.

| Step (time)   | `in_valid` / `in_ready` | `in_data` | `push` | `count` | Reference queue    | `out_data`       |
| ------------- | ----------------------- | --------- | ------ | ------- | ------------------ | ---------------- |
| 1 (10 ns)     | 1 / 1                   | `0x54`    | 1      | 0       | `[]`               | `0x54` (invalid) |
| 2 (20 ns)     | 1 / 1                   | `0x00`    | 1      | 1       | `[0x54]`           | `0x54`           |
| 3 (30 ns)     | 1 / 0                   | `0x00`    | 0      | 2       | `[0x54, 0x00]`     | `0x54`           |
| **4 (40 ns)** | **1 / 0**               | `0x00`    | **0**  | **2**   | **`[0x54, 0x00]`** | **`0x00`**       |
| 5 (50 ns)     | 0 / 0                   | `0x00`    | 0      | 2       | `[0x54, 0x00]`     | `0x00`           |

At 10 ns the FIFO is empty and `out_valid=0`, so the displayed byte has no significance. From 20 ns onward, `out_valid=1`. The consumer accepts no byte during the trace (`pop=0`).

## Root cause

At **30 ns**, `rd_addr` and `wr_addr` both point to slot 0. This is legal in a full two-entry circular FIFO because the write pointer has wrapped around to the oldest occupied slot. The producer offers `0x00`, but `in_ready=0`, so `push=0`. The buggy RTL uses `in_valid` alone as the memory write enable. That lets the blocked offer write to slot 0.

At **40 ns**, the waveform shows `data[0]` (named `data<0>` in the VCD) has changed from `0x54` to `0x00`. Both pointers still point to slot 0 and `count` is still 2. The checker retains `u_spec.fst_byte=0x54`, while the FIFO reads `0x00` from the overwritten slot. This is the first sample where the enabled `oldest_first` assertion, `out_data == fst_byte`, is false.

## Fix

Gate the memory write with `push`, the same signal that advances the write pointer.

```diff
-if (in_valid)
+if (push)
     data[wr_addr] <= in_data;
```

With this guard, the blocked offer at 30 ns leaves slot 0 at `0x54`, preserving the oldest accepted byte for the consumer.
