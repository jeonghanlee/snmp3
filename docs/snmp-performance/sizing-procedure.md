# Size a new device

You find the group size, the request timeout, and the expected device load for a new device class before you put it into a monitoring schedule. The procedure measures the idle request time and a short sweep, fits a cost model, and confirms the prediction with a sustained run.

Abbreviations on this page: K is the number of objects in one request, and p95 is the 95th percentile. NMC2 and NMC3 are the second and third generation of the network management card (NMC) in the APC AP8932 power distribution unit.

## Prerequisites

- The tools built and the Bash variables `T`, `O`, `OUT`, `BIN`, `TOOLS`, and `PHASE` set, as in [Measure device request performance](test-procedure.md).
- The permission of the owner of the device for the sustained run in step 5. A person must be present.
- No other client on the device.
- A shell at the repository root, because the commands use paths relative to it.

## Steps

1. To measure the idle request time, run phase 0:

    ```bash
    "${PHASE[@]}" phase0
    ```

2. To measure a few group sizes, run phase 1 with the K values 2, 8, and 32:

    ```bash
    "${PHASE[@]}" phase1 --ks 2,8,32
    ```

3. To print the fit of the request time as `fixed + per_object * K`, run:

    ```bash
    python3 "$TOOLS/summarize_results.py" "$OUT"
    ```

4. To predict the cycle time of each tier, calculate `ceil(n / K) * (fixed + per_object * K)` with the fit from step 3. Then calculate the device occupancy as the sum over the tiers of the cycle time divided by the period.

5. To measure the schedule, run phase 4:

    ```bash
    "${PHASE[@]}" phase4
    ```

6. Optional: to lower the occupancy, lengthen the periods with `--state-ms`, `--meas-ms`, and `--slow-ms`, then run step 5 again. Phase 4 has no option to increase its request window.

## Verification

The schedule passes when no tier overruns its period, lost requests are below 0.5 percent, and the second client p95 ratio is at most 2. The [decision rules](test-reference.md#decision-rules-for-results) list these conditions.

In the reference run, the measured occupancy exceeded the prediction; the model omits queueing between tiers. The run predicted 15 percent and measured about 32 percent on NMC2, and predicted 0.7 percent and measured 1.3 percent on NMC3 (see the [prediction against measurement](results.md#prediction-against-measurement) table). NMC2's second-client p95 ratio of 2.03 fails the limit of 2; NMC3's ratio of 0.73 passes. These observations establish no general occupancy limit. On NMC2 at K = 10, two or three requests in flight shortened a pass by 12 and 18 percent.
