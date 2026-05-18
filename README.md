# 32-bit ALU & Neural Network Accelerator (AI Accelerator)

A hardware design and verification project implementing a custom 32-bit Arithmetic Logic Unit (ALU) integrated into a 3-neuron digital neural network accelerator. The entire system is designed from scratch using Verilog HDL and verified in the QuestaSim environment. Developed as part of the Digital Systems course at the Aristotle University of Thessaloniki (AUTH).

## ✨ Features
- **32-bit Arithmetic Logic Unit (ALU):** Supports core arithmetic and logical operations with built-in hardware overflow protection.
- **3-Neuron AI Accelerator Architecture:** Coordinates hardware-level parallel calculations for basic neural operations.
- **Custom Hardware Submodules:**
  - Multiply-Accumulate (MAC) units optimized for fast dot-product computing.
  - 16x32-bit custom Register File for efficient data storage.
  - Read-Only Memory (ROM) unit initialized with pre-trained weights and biases.
- **7-Stage Control Unit:** Central coordination of the execution pipeline managed by a robust, hazard-free **Moore Finite State Machine (FSM)**.
- **Full Verification:** 100% test pass rate achieved via comprehensive testbenches verifying corner cases, arithmetic boundaries, and overall control flow.

## 🛠️ Tools & Technologies
- **Hardware Description Language:** Verilog HDL
- **Simulation & Verification Suite:** Siemens QuestaSim / ModelSim
- **Design Methodology:** Structural & Behavioral Modeling, Finite State Machine Design

## 📐 Architecture Overview
The core control unit orchestrates data fetching from the internal ROM, feeds the custom 16x32-bit Register File, and channels inputs directly into the specialized MAC units. The 32-bit ALU performs the mathematical operations sequentially or in parallel under the strict timing rules of a 7-stage Moore FSM, preventing state corruption and maintaining pipeline data integrity.

## 🚀 How to Run & Simulate
1. Open **QuestaSim / ModelSim**.
2. Create a new project and add all the `.v` source files along with the provided top-level testbench.
3. Compile all design units:
   ```bash
   vlog *.v
