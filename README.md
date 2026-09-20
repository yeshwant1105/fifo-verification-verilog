# Synchronous FIFO Verification Environment

A modular, self-checking verification environment for an 8-bit, 16-entry synchronous FIFO implemented in Verilog.

This project demonstrates a structured RTL verification workflow using randomized stimulus, a generator, driver, monitor, reference-model scoreboard, self-checking mechanisms, and GTKWave waveform analysis.

---

## Project Overview

This project verifies the functionality of a synchronous FIFO using an independent reference model.

The verification environment generates randomized read/write transactions and compares the behavior of the FIFO DUT against the expected behavior of the reference model.

### DUT Configuration

| Parameter | Value |
|---|---:|
| Data Width | 8 bits |
| FIFO Depth | 16 entries |
| Clock | Single synchronous clock |
| Reset | Synchronous, active-high |
| Write Interface | `wr_en`, `din` |
| Read Interface | `rd_en`, `dout` |
| Status Flags | `full`, `empty` |

---

## Verification Architecture

                    +-----------------+
                    |    Generator    |
                    |                 |
                    | Random Read/    |
                    | Write Stimulus  |
                    +--------+--------+
                             |
                             v
                    +-----------------+
                    |     Driver      |
                    |                 |
                    | Applies DUT     |
                    | Transactions    |
                    +--------+--------+
                             |
                             v
                    +-----------------+
                    |    FIFO DUT     |
                    |                 |
                    | 8-bit x 16      |
                    | Synchronous     |
                    | FIFO            |
                    +--------+--------+
                             |
                             v
                    +-----------------+
                    |    Monitor      |
                    |                 |
                    | Captures DUT    |
                    | Transactions    |
                    +--------+--------+
                             |
                             v
                    +-----------------+
                    |   Scoreboard    |
                    |                 |
                    | Reference FIFO  |
                    | Model + Checks  |
                    +-----------------+

---

## Verification Components

### 1. Generator

**File:** `tb/fifo_generator.v`

The generator creates randomized FIFO transactions.

It generates:

- Random write enables
- Random read enables
- Random 8-bit input data
- Reset sequence
- 100 transaction opportunities

The generator is synchronized to the testbench clock.

---

### 2. Driver

**File:** `tb/fifo_driver.v`

The driver receives transactions from the generator and applies them to the FIFO DUT.

Transactions are prepared around the falling clock edge so that the DUT can safely sample them on the following rising edge.

---

### 3. Monitor

**File:** `tb/fifo_monitor.v`

The monitor observes the DUT after each FIFO clock edge and captures:

- Reset
- Write enable
- Read enable
- Input data
- Output data
- Full flag
- Empty flag

The captured transaction information is forwarded to the scoreboard.

---

### 4. Scoreboard

**File:** `tb/fifo_scoreboard.v`

The scoreboard contains an independent reference FIFO model.

For every transaction, it:

1. Determines whether a write operation is accepted.
2. Determines whether a read operation is accepted.
3. Stores accepted writes in the reference FIFO.
4. Compares accepted reads against the oldest reference value.
5. Updates the reference FIFO pointers and occupancy.
6. Verifies the `full` flag.
7. Verifies the `empty` flag.
8. Maintains PASS and FAIL counters.

This creates a self-checking verification environment.

---

## FIFO Operations Verified

### Write Operation

A write is accepted when:

    wr_en = 1
    full  = 0

The input data is stored in the FIFO.

### Read Operation

A read is accepted when:

    rd_en = 1
    empty = 0

The oldest valid FIFO element is returned on `dout`.

### Simultaneous Read and Write

The verification environment also exercises transactions where both:

    wr_en = 1
    rd_en = 1

occur during the same clock cycle.

### Empty Condition

The FIFO is expected to assert:

    empty = 1

when no valid data is stored.

### Full Condition

The FIFO is expected to assert:

    full = 1

when all 16 entries are occupied.

### FIFO Ordering

The scoreboard verifies the fundamental FIFO property:

    First Data Written
            |
            v
    First Data Read

Data must be returned in the same order in which it was accepted.

---

## Verification Strategy

The verification environment uses randomized transactions to exercise different FIFO states.

The reference model independently tracks:

- Write pointer
- Read pointer
- FIFO occupancy
- Stored data
- Full state
- Empty state

The DUT and reference model are compared transaction-by-transaction.

The scoreboard determines whether each operation is legally accepted based on the current reference FIFO state.

---

## Verification Results

The final simulation produced:

    ========================================
           FIFO VERIFICATION RESULTS
    ========================================
    PASS = 493
    FAIL = 0
    STATUS = PASS
    ========================================

### Summary

| Metric | Result |
|---|---:|
| Total Checks | 493 |
| Passed | 493 |
| Failed | 0 |
| Final Status | PASS |

The final verification run successfully checked FIFO data integrity, FIFO ordering, status flags, reset behavior, and randomized read/write activity.

---

## Waveform

GTKWave was used to inspect the FIFO transaction behavior.

The waveform includes:

- Clock
- Reset
- Read enable
- Write enable
- Input data
- Output data
- Full flag
- Empty flag
- Monitor activity
- Scoreboard activity

![FIFO Verification Waveform](images/fifo-verification-waveform.png)

---

## Project Structure

    fifo-verification-verilog/
    |
    +-- docs/
    |
    +-- images/
    |   +-- fifo-verification-waveform.png
    |
    +-- rtl/
    |   +-- synchronous_fifo.v
    |
    +-- sim/
    |   +-- .gitkeep
    |
    +-- tb/
    |   +-- fifo_generator.v
    |   +-- fifo_driver.v
    |   +-- fifo_monitor.v
    |   +-- fifo_scoreboard.v
    |   +-- fifo_verification_tb.v
    |
    +-- .gitignore
    +-- LICENSE
    +-- README.md

---

## File Responsibilities

| File | Description |
|---|---|
| `rtl/synchronous_fifo.v` | Synchronous FIFO RTL design |
| `tb/fifo_generator.v` | Random transaction generation |
| `tb/fifo_driver.v` | Applies transactions to the DUT |
| `tb/fifo_monitor.v` | Captures DUT activity |
| `tb/fifo_scoreboard.v` | Reference FIFO model and checking |
| `tb/fifo_verification_tb.v` | Top-level verification environment |
| `images/fifo-verification-waveform.png` | GTKWave verification waveform |

---

## Running the Simulation

### Requirements

- Icarus Verilog
- GTKWave
- Git
- VS Code or another text editor

### Compile

From the project root:

    iverilog -g2012 -o sim/fifo_tb \
    tb/fifo_generator.v \
    tb/fifo_driver.v \
    tb/fifo_monitor.v \
    tb/fifo_scoreboard.v \
    tb/fifo_verification_tb.v \
    rtl/synchronous_fifo.v

### Run

    vvp sim/fifo_tb

Expected result:

    ========================================
           FIFO VERIFICATION RESULTS
    ========================================
    PASS = 493
    FAIL = 0
    STATUS = PASS
    ========================================

### View Waveform

    gtkwave sim/fifo_verification.vcd

---

## Key Verification Concepts Demonstrated

This project demonstrates practical RTL verification concepts including:

- Modular testbench architecture
- Transaction generation
- Randomized stimulus
- DUT driving
- Signal monitoring
- Reference-model verification
- Scoreboards
- Self-checking testbenches
- FIFO data integrity
- FIFO ordering
- Boundary-condition verification
- Reset verification
- Synchronous design timing
- Waveform-based debugging
- PASS/FAIL metrics

---

## Debugging During Development

During development, the initial verification environment produced:

    PASS = 492
    FAIL = 1
    STATUS = FAIL

The failure was:

    EMPTY FLAG FAIL
    EXPECTED = 1
    ACTUAL   = 0

The issue was identified as a reference-model timing mismatch.

The monitor observes the DUT after the clock edge, meaning the `full` and `empty` flags represent the FIFO state after the transaction.

The scoreboard was initially checking the flags against the state before the transaction.

The scoreboard was therefore corrected to use the following sequence:

    Determine accepted operations
              |
              v
    Check read data
              |
              v
    Update reference FIFO
              |
              v
    Calculate new FIFO state
              |
              v
    Check FULL / EMPTY

After correcting the model timing, the final verification result became:

    PASS = 493
    FAIL = 0
    STATUS = PASS

This debugging process demonstrates the importance of aligning the verification reference model with the DUT's actual sequential timing.

---

## Design Verification Flow

The project follows this simplified verification flow:

    Stimulus Generation
            |
            v
    Transaction Driving
            |
            v
    DUT Execution
            |
            v
    Transaction Monitoring
            |
            v
    Reference Model
            |
            v
    Scoreboard Comparison
            |
            v
    PASS / FAIL

This architecture provides a foundation for more advanced verification methodologies such as SystemVerilog constrained-random verification and UVM.

---

## Future Improvements

Potential extensions include:

- Directed full/empty boundary tests
- Constrained-random stimulus
- Functional coverage
- SystemVerilog assertions
- FIFO occupancy coverage
- Error injection
- Parameterized verification
- SystemVerilog class-based testbench
- UVM-based FIFO verification

---

## Tools

- Verilog
- Icarus Verilog
- GTKWave
- VS Code
- Git
- GitHub

---

## Learning Outcomes

This project provided practical experience with:

1. Building a modular RTL verification environment.
2. Creating a reference model for a sequential DUT.
3. Developing a self-checking scoreboard.
4. Verifying FIFO ordering and data integrity.
5. Handling synchronous reset and clock timing.
6. Debugging verification failures using waveform analysis.
7. Measuring verification results using PASS/FAIL metrics.
8. Understanding the relationship between DUT timing and reference-model timing.

---

## Author

**Yeshwant Chintakindi**

ECE / VLSI Engineering

GitHub: https://github.com/yeshwant1105