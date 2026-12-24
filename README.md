# FPGA Programmable Stopwatch and Timer

A Verilog stopwatch and countdown timer for the Digilent Basys 3. The onboard four-digit seven-segment display shows time as `SS.hh` (seconds and hundredths), from `00.00` to `99.99`. The board switches select one of four modes and can set a starting time in whole seconds.

## Controls

| Board control | Function |
| --- | --- |
| Center button (`BTNC`) | Start, pause, or resume counting |
| Up button (`BTNU`) | Load the selected mode and starting time, then wait for Start |
| `SW9:SW8` | Select the mode |
| `SW7:SW4` | Set the tens digit of the preset in binary-coded decimal (BCD) |
| `SW3:SW0` | Set the ones digit of the preset in BCD |

Set the switches first, then press **Up** to load the settings. Press **Center** to start. Press **Center** again to pause, and again to resume. When the timer reaches its limit, the display holds that value until you press **Up**.

| `SW9:SW8` | Mode | Starts at | Stops at |
| --- | --- | --- | --- |
| `00` | Stopwatch | `00.00` | `99.99` |
| `01` | Full-range countdown | `99.99` | `00.00` |
| `10` | Count up from a preset | Preset seconds | `99.99` |
| `11` | Count down from a preset | Preset seconds | `00.00` |

Each preset digit must be between `0000` (0) and `1001` (9). The design assumes valid BCD switch settings.

**Try a 25-second countdown.** Set `SW9:SW8` to `11`, `SW7:SW4` to `0010` (2), and `SW3:SW0` to `0101` (5). Press **Up** to load `25.00`, then press **Center** to start counting down to `00.00`.

## Build and program the Basys 3

You’ll need a Digilent Basys 3, a USB data cable with a Micro-USB connector for the board, and AMD Vivado with Artix-7 device support. The project was saved in **Vivado 2025.1** and targets `xc7a35tcpg236-1`.

1. Clone the repository.

   ```bash
   git clone https://github.com/devanmehta/FPGA-Programmable-Stopwatch-Timer.git
   ```

2. In Vivado, open [Lab_6.xpr](Lab_6.xpr) from the cloned folder. The project uses `stopwatch_top` as its top module and includes [basys3.xdc](Lab_6.srcs/constrs_1/new/basys3.xdc) for the board pins and 100 MHz clock constraint.
3. In the Flow Navigator, select **Generate Bitstream**. If Vivado prompts you to launch synthesis and implementation, confirm and wait for the build to finish.
4. Connect the PC to the board’s **PROG** USB port (`J4`) and turn the board on. In Vivado, select **Open Hardware Manager → Open Target → Auto Connect**.
5. Select the detected Artix-7 FPGA and click **Program Device**. Confirm that the selected bitstream is `Lab_6.runs/impl_1/stopwatch_top.bit`, then click **Program**.
6. Set the mode switches and press **Up**, then **Center**. For a quick check, set `SW9:SW8` to `00` and verify that the display starts at `00.00`, counts up, and holds its value when paused.

## How the design works

| Module | Role |
| --- | --- |
| [`stopwatch_top`](Lab_6.srcs/sources_1/new/stopwatch_top.v) | Connects the board I/O to the control, timing, and display modules |
| [`button_handler`](Lab_6.srcs/sources_1/new/button_handler.v) | Synchronizes and debounces the buttons and produces one pulse per press |
| [`controller`](Lab_6.srcs/sources_1/new/controller.v) | Controls the load, hold, run, and done states |
| [`tick_generator`](Lab_6.srcs/sources_1/new/tick_generator.v) | Derives a 10 ms clock-enable pulse from the 100 MHz board clock and preserves a partial tick when paused |
| [`timer_datapath`](Lab_6.srcs/sources_1/new/timer_datapath.v) | Stores the four decimal digits in BCD and increments or decrements them with carry or borrow |
| [`seven_seg_driver`](Lab_6.srcs/sources_1/new/seven_seg_driver.v) | Multiplexes the four display digits and lights the decimal point after the seconds |

Hardware references are available in the [Digilent Basys 3 Reference Manual](https://digilent.com/reference/_media/reference/programmable-logic/basys-3/basys3_rm.pdf) and the [Vivado Programming and Debugging Guide](https://docs.amd.com/r/2025.1-English/ug908-vivado-programming-debugging/Programming-the-Device).
