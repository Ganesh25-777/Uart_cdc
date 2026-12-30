# UART Transmitter & Receiver in Verilog (Nexys A7-100T)

A synthesizable **8N1 UART (Universal Asynchronous Receiver-Transmitter)** implemented in Verilog HDL and verified on the **Digilent Nexys A7-100T** FPGA board using Vivado.

## Features
* **Configurable Baud Rate:** Parameterized `cpb` (Clocks Per Bit) and `hcpb` (Half-Clocks Per Bit) supporting **115,200 baud** on a **100 MHz** system clock (`cpb = 868`, `hcpb = 434`).
* **Mid-Bit Sampling & Metastability Protection:** Uses a 2-flop synchronizer (`rx_sync1`, `rx_sync2`) on the incoming serial line and samples at the exact center of the Start, Data (`D0`–`D7`), and Stop bits.
* **Edge-Triggered Transmission:** Synchronizes the `BTNC` push-button with a rising-edge detector so a single button press transmits one byte cleanly.
* **Hardware Verification:** Tested in simulation (`uart_tb.v`) across dual clock domains (100 MHz TX to 50 MHz RX) and deployed on the Nexys A7-100T using slide switches (`SW[7:0]`), push-buttons (`BTNC`, `BTNU`), and onboard LEDs (`LED[7:0]`).

## Project Structure
```text
├── uart_tx.v           # Parameterized UART Transmitter FSM (IDLE, START, DATA, STOP)
├── uart_rx.v           # Parameterized UART Receiver FSM with 2-flop synchronizer
├── uart_top.v          # Top-level module for Nexys A7-100T (Switch TX + LED RX)
├── uart_tb.v           # Dual-clock testbench (100 MHz TX -> 50 MHz RX)
├── nexys_a7_uart.xdc   # Pin & 100 MHz clock constraints for Nexys A7-100T
└── README.md
```

## Hardware Mapping (Nexys A7-100T)

| Signal | Board Pin | I/O | Description |
| :--- | :--- | :--- | :--- |
| `clk` | `E3` | Input | 100 MHz onboard oscillator |
| `reset` | `M18` (`BTNU`) | Input | Active-high system reset |
| `btnc` | `N17` (`BTNC`) | Input | Triggers single-byte UART transmission |
| `sw[7:0]` | `J15` – `R13` | Input | 8-bit data byte (`tx_data`) to transmit |
| `led[7:0]` | `H17` – `U16` | Output | Displays last received byte (`rx_data`) |
| `uart_rx_pin` | `C4` | Input | USB-UART RX (from PC) |
| `uart_tx_pin` | `D4` | Output | USB-UART TX (to PC) |

## How to Run
1. **Simulation:** Add `uart_tx.v`, `uart_rx.v`, and `uart_tb.v` in Vivado and run Behavioral Simulation for `100 us`.
2. **Hardware Deployment:**
   * Add `uart_top.v` (set as Top) and `nexys_a7_uart.xdc`.
   * Run **Synthesis → Implementation → Generate Bitstream** and program the Nexys A7-100T.
   * Set an 8-bit value on `SW[7:0]` and press **`BTNC`** to transmit.