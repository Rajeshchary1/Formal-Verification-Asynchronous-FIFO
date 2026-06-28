\# Formal Verification of Cummings Asynchronous FIFO



\## Overview



This project demonstrates formal verification of Clifford E. Cummings' asynchronous FIFO using SystemVerilog Assertions.



The verification focuses on proving correctness without simulation by exhaustively checking all reachable states.



\---



\## Design



\- Dual clock FIFO

\- Gray-coded pointers

\- Two-stage synchronizers

\- Asynchronous full/empty detection



\---



\## Verification Methodology



Formal verification using SystemVerilog Assertions.



Properties include:



\- Reset behavior

\- Binary pointer increment

\- Gray-code correctness

\- Pointer synchronization

\- Full flag correctness

\- Empty flag correctness

\- Overflow protection

\- Underflow protection

\- Memory write correctness

\- Memory read correctness

\- Data integrity

\- Pointer wrap-around

\- Simultaneous read/write

\- Functional coverage



\---



\## Results



All assertions proven.



No counterexamples.



100% proof convergence.



\---



\## Tools



\- Cadence JasperGold

\- SystemVerilog Assertions

