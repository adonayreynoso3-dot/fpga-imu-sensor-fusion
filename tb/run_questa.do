transcript on
if {[file exists work]} {vdel -lib work -all}
vlib work

vlog ../rtl/imu_datapath.v
vlog ../rtl/imu_controller.v
vlog ../rtl/imu_fusion_core.v
vlog ../rtl/uart_rx.v
vlog ../rtl/uart_tx.v
vlog ../rtl/imu_uart_packet_rx.v
vlog ../rtl/imu_uart_packet_tx.v
vlog ../rtl/imu_fusion_de2i150.v

vlog tb_imu_fusion_core.v
vlog tb_imu_uart_packet_rx.v
vlog tb_uart_loopback.v

vsim work.tb_imu_fusion_core
run -all
quit -sim

vsim work.tb_imu_uart_packet_rx
run -all
quit -sim

vsim work.tb_uart_loopback
run -all
quit -f
