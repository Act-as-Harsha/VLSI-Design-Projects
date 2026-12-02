# ============================================================
# PYNQ-Z2 | FPGA: xc7z020clg400-1
# FIFO top-level: fifo (DATA_SIZE = 3)
# ============================================================

# 125 MHz onboard PL clock
set_property -dict {PACKAGE_PIN H16 IOSTANDARD LVCMOS33} [get_ports {clk}]
create_clock -name fifo_clk -period 8.000 -waveform {0.000 4.000} [get_ports {clk}]

# 3-bit write data input (SW0, SW1, BTN3)
set_property -dict {PACKAGE_PIN M20 IOSTANDARD LVCMOS33} [get_ports {write_data_in[0]}]
set_property -dict {PACKAGE_PIN M19 IOSTANDARD LVCMOS33} [get_ports {write_data_in[1]}]
set_property -dict {PACKAGE_PIN L19 IOSTANDARD LVCMOS33} [get_ports {write_data_in[2]}]

# FIFO control inputs (BTN0, BTN1, BTN2)
set_property -dict {PACKAGE_PIN D19 IOSTANDARD LVCMOS33} [get_ports {reset}]
set_property -dict {PACKAGE_PIN D20 IOSTANDARD LVCMOS33} [get_ports {read_from_fifo}]
set_property -dict {PACKAGE_PIN L20 IOSTANDARD LVCMOS33} [get_ports {write_to_fifo}]

# 3-bit read data output (LD0, LD1, LD2)
set_property -dict {PACKAGE_PIN R14 IOSTANDARD LVCMOS33} [get_ports {read_data_out[0]}]
set_property -dict {PACKAGE_PIN P14 IOSTANDARD LVCMOS33} [get_ports {read_data_out[1]}]
set_property -dict {PACKAGE_PIN N16 IOSTANDARD LVCMOS33} [get_ports {read_data_out[2]}]

# FIFO status outputs (LD3, LD4_B)
set_property -dict {PACKAGE_PIN M14 IOSTANDARD LVCMOS33} [get_ports {empty}]
set_property -dict {PACKAGE_PIN L15 IOSTANDARD LVCMOS33} [get_ports {full}]