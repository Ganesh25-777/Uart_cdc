# UART Transmitter & Receiver with Clock Domain Crossing (Nexys A7-100T)

A synthesizable **8N1 UART (Universal Asynchronous Receiver-Transmitter)** implemented in Verilog HDL, featuring **Clock Domain Crossing (CDC)** verification between independent clock domains and hardware deployment on the **Digilent Nexys A7-100T (Artix-7 FPGA)** using Vivado 2025.1.

## Features
* **Parameterized Baud Rate Generation:** Configurable Clocks Per Bit (`cpb`) and Half-Clocks Per Bit (`hcpb`) supporting **115,200 baud** across different clock frequencies (`868` cycles @ 100 MHz, `434` cycles @ 50 MHz).
* **Clock Domain Crossing (CDC) & Metastability Protection:** Uses a 2-flop synchronizer (`rx_sync1`, `rx_sync2`) to safely transfer asynchronous serial data into the receiver's clock domain without metastability.
* **Mid-Bit Sampling:** Detects the Start bit falling edge, waits half a bit period (`hcpb`) to verify the Start bit center, and samples all 8 data bits (`D0`–`D7`) and the Stop bit at their exact midpoints.
* **Edge-Triggered Transmission:** Synchronizes `BTNC` with a 2-flop synchronizer and rising-edge detector so one button press sends a single byte cleanly.
* **Hardware Verified:** Verified in behavioral simulation (`uart_tb.v`) across 100 MHz and 50 MHz domains and deployed on the Nexys A7-100T using slide switches (`SW[7:0]`), push-buttons (`BTNC`, `BTNU`), and onboard LEDs (`LED[7:0]`). 

## Repository Structure
```text
Uart_cdc/
├── uart.srcs/
│   ├── constrs_1/
│   │   └── new/
│   │       └── nexys_a7_uart.xdc   # Pin & 100 MHz clock constraints for Nexys A7-100T
│   ├── sim_1/
│   │   └── new/
│   │       └── uart_tb.v           # Cross-clock testbench (100 MHz TX -> 50 MHz RX)
│   ├── sources_1/
│   │   └── new/
│   │       ├── uart_tx.v           # Parameterized UART Transmitter FSM
│   │       ├── uart_rx.v           # Parameterized UART Receiver FSM with 2-FF synchronizer
│   │       └── uart_top.v          # Top-level module for Nexys A7-100T
│   └── utils_1/
│       └── imports/
│           └── synth_1/
│               └── uart_tx.dcp     # Incremental synthesis checkpoint
├── .gitignore                      # Vivado build & cache exclusions
├── README.md                       # Project documentation
└── uart.xpr                        # Vivado 2025.1 project file
```

## Timing Parameters

| Clock Domain | Baud Rate | Cycles per Bit (`cpb`) | Half-Bit Offset (`hcpb`) | Bit Period |
| :--- | :--- | :--- | :--- | :--- |
| **100 MHz** (Nexys A7 / TX Sim) | 115,200 | `868` | `434` | `8.68 µs` |
| **50 MHz** (RX Sim) | 115,200 | `434` | `217` | `8.68 µs` |

## Hardware Pin Mapping (Nexys A7-100T)

| Port | Board Pin | Direction | Function |
| :--- | :--- | :--- | :--- |
| `clk` | `E3` | Input | 100 MHz onboard oscillator |
| `reset` | `M18` (`BTNU`) | Input | Active-high system reset |
| `btnc` | `N17` (`BTNC`) | Input | Triggers single-byte UART transmission |
| `sw[7:0]` | `J15` – `R13` | Input | 8-bit data byte (`tx_data`) to transmit |
| `led[7:0]` | `H17` – `U16` | Output | Displays last received 8-bit byte (`rx_data`) |
| `uart_rx_pin` | `C4` | Input | USB-UART RX (from PC) |
| `uart_tx_pin` | `D4` | Output | USB-UART TX (to PC) |

## How to Run in Vivado
1. **Open Project:** Launch Vivado and open `uart.xpr`.
2. **Behavioral Simulation:**
   * Ensure `uart_tb.v` is set as the simulation top module.
   * Run Behavioral Simulation for **`100 us`** (`run 100us`) to observe the complete 10-bit UART frame (`0xA5`) cross from the 100 MHz TX domain into the 50 MHz RX domain.
3. **Hardware Deployment (Nexys A7-100T):**
   * Ensure `uart_top.v` is set as the design top module.
   * Run **Synthesis → Implementation → Generate Bitstream** and program the board via Hardware Manager.
   * Set an 8-bit pattern on `SW[7:0]` and press **`BTNC`** to transmit; press **`BTNU`** to reset .
