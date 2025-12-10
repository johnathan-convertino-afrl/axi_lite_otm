#******************************************************************************
# file:    tb_cocotb.py
#
# author:  JAY CONVERTINO
#
# date:    2025/03/04
#
# about:   Brief
# Cocotb test bench
#
# license: License MIT
# Copyright 2025 Jay Convertino
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to
# deal in the Software without restriction, including without limitation the
# rights to use, copy, modify, merge, publish, distribute, sublicense, and/or
# sell copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in
# all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
# FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS
# IN THE SOFTWARE.
#
#******************************************************************************

import random
import itertools

import cocotb
from cocotb.clock import Clock
from cocotb.utils import get_sim_time
from cocotb.triggers import FallingEdge, RisingEdge, Timer, Event, ReadWrite
from cocotb.types import Logic
from cocotb.binary import BinaryValue
from cocotbext.axi import AxiLiteBus, AxiLiteMaster, AxiLiteRam

# Function: random_bool
# Return a infinte cycle of random bools
#
# Returns: List
def random_bool():
  temp = []

  for x in range(0, 256):
    temp.append(bool(random.getrandbits(1)))

  return itertools.cycle(temp)

# Function: start_clock
# Start the simulation clock generator.
#
# Parameters:
#   dut - Device under test passed from cocotb test function
def start_clock(dut):
  cocotb.start_soon(Clock(dut.aclk, 2, units="ns").start())

# Function: reset_dut
# Cocotb coroutine for resets, used with await to make sure system is reset.
async def reset_dut(dut):
  dut.arstn.value = 0
  await Timer(200, units="ns")
  dut.arstn.value = 1

# Function: increment_test_read
# Coroutine that is identified as a test routine. Read data from the device at the proper address and region.
#
# Parameters:
#   dut - Device under test passed from cocotb.
@cocotb.test()
async def increment_test_read(dut):

  start_clock(dut)

  axil_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "s_axi_perf"), dut.aclk, dut.arstn, False)

  await reset_dut(dut)

  for x in range(0, 16, 4):
    payload_bytes = x.to_bytes(4, "little")
    
    data = await axil_master.read(0x44A00000 , 4)

  for x in range(0, 16, 4):
    payload_bytes = x.to_bytes(4, "little")
    
    data = await axil_master.read(0x44A10000 , 4)
    
  for x in range(0, 16, 4):
    payload_bytes = x.to_bytes(4, "little")
    
    data = await axil_master.read(0x44A20000 , 4)
    
# Function: increment_test_write
# Coroutine that is identified as a test routine. Read data from the device at the proper address and region.
#
# Parameters:
#   dut - Device under test passed from cocotb.
@cocotb.test()
async def increment_test_write(dut):

  start_clock(dut)

  axil_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "s_axi_perf"), dut.aclk, dut.arstn, False)

  await reset_dut(dut)

  #gpio
  for x in range(0, 16, 4):
    payload_bytes = x.to_bytes(4, "little")
    
    data = await axil_master.write(0x44A00000 , payload_bytes)
    
  for x in range(0, 16, 4):
    payload_bytes = x.to_bytes(4, "little")
    
    data = await axil_master.read(0x44A00000 , 4)

  #uart
  for x in range(0, 16, 4):
    payload_bytes = x.to_bytes(4, "little")
    
    data = await axil_master.write(0x44A10004 , payload_bytes)
    
  await Timer(100, units="us")
  
  for x in range(0, 8, 4):
    payload_bytes = x.to_bytes(4, "little")
    
    data = await axil_master.read(0x44A10000 , 4)
  
  #spi
  # for x in range(0, 16, 4):
  payload_bytes = int(0xAA).to_bytes(4, "little")
  
  data = await axil_master.write(0x44A20004 , payload_bytes)
    
  await Timer(100, units="us")
  
  data = await axil_master.read(0x44A20000 , 4)
  
  
  for x in range(8, 16, 4):
    payload_bytes = x.to_bytes(4, "little")
    
    data = await axil_master.read(0x44A10000 , 4)
    
    # assert data.data == payload_bytes, "Data written to RAM does not match read data."
    
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     data = await axil_master.read(0x44A10000 + x, dut.BUS_WIDTH.value)
#   
#     assert data.data == payload_bytes, "Data written to RAM does not match read data."
#     
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     data = await axil_master.read(0x44A20000 + x, dut.BUS_WIDTH.value)
#   
#     assert data.data == payload_bytes, "Data written to RAM does not match read data."

# # Function: increment_test_random_read
# # Coroutine that is identified as a test routine. Read data from the device at the proper address and region.
# #
# # Parameters:
# #   dut - Device under test passed from cocotb.
# @cocotb.test()
# async def increment_test_random_read(dut):
# 
#   start_clock(dut)
# 
#   axil_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "s_axi"), dut.aclk, dut.arstn, False)
#   
#   axil0_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi0"), dut.aclk, dut.arstn, False, 65536)
#   axil1_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi1"), dut.aclk, dut.arstn, False, 65536)
#   axil2_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi2"), dut.aclk, dut.arstn, False, 65536)
#   
#   axil_master.read_if.r_channel.set_pause_generator(random_bool())
# 
#   await reset_dut(dut)
# 
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     axil0_ram.write(x, bytearray(payload_bytes))
#     
#     data = await axil_master.read(0x44A00000 + x, dut.BUS_WIDTH.value)
#   
#     assert data.data == payload_bytes, "Data written to RAM does not match read data."
#     
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     axil1_ram.write(x, bytearray(payload_bytes))
#     
#     data = await axil_master.read(0x44A10000 + x, dut.BUS_WIDTH.value)
#   
#     assert data.data == payload_bytes, "Data written to RAM does not match read data."
#     
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     axil2_ram.write(x, bytearray(payload_bytes))
#     
#     data = await axil_master.read(0x44A20000 + x, dut.BUS_WIDTH.value)
#   
#     assert data.data == payload_bytes, "Data written to RAM does not match read data."
#     
# # Function: increment_test_random_read_address
# # Coroutine that is identified as a test routine. Read data from the device at the proper address and region.
# #
# # Parameters:
# #   dut - Device under test passed from cocotb.
# @cocotb.test()
# async def increment_test_random_read_address(dut):
# 
#   start_clock(dut)
# 
#   axil_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "s_axi"), dut.aclk, dut.arstn, False)
#   
#   axil0_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi0"), dut.aclk, dut.arstn, False, 65536)
#   axil1_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi1"), dut.aclk, dut.arstn, False, 65536)
#   axil2_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi2"), dut.aclk, dut.arstn, False, 65536)
#   
#   axil0_ram.read_if.ar_channel.set_pause_generator(random_bool())
#   axil1_ram.read_if.ar_channel.set_pause_generator(random_bool())
#   axil2_ram.read_if.ar_channel.set_pause_generator(random_bool())
# 
#   await reset_dut(dut)
# 
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     axil0_ram.write(x, bytearray(payload_bytes))
#     
#     data = await axil_master.read(0x44A00000 + x, dut.BUS_WIDTH.value)
#   
#     assert data.data == payload_bytes, "Data written to RAM does not match read data."
#     
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     axil1_ram.write(x, bytearray(payload_bytes))
#     
#     data = await axil_master.read(0x44A10000 + x, dut.BUS_WIDTH.value)
#   
#     assert data.data == payload_bytes, "Data written to RAM does not match read data."
#     
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     axil2_ram.write(x, bytearray(payload_bytes))
#     
#     data = await axil_master.read(0x44A20000 + x, dut.BUS_WIDTH.value)
#   
#     assert data.data == payload_bytes, "Data written to RAM does not match read data."
#     
#     
# # Function: increment_test_write
# # Coroutine that is identified as a test routine. Write data to the device at the proper address and region.
# #
# # Parameters:
# #   dut - Device under test passed from cocotb.
# @cocotb.test()
# async def increment_test_write(dut):
# 
#   start_clock(dut)
# 
#   axil_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "s_axi"), dut.aclk, dut.arstn, False)
#   
#   axil0_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi0"), dut.aclk, dut.arstn, False, 65536)
#   axil1_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi1"), dut.aclk, dut.arstn, False, 65536)
#   axil2_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi2"), dut.aclk, dut.arstn, False, 65536)
# 
#   await reset_dut(dut)
# 
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     await axil_master.write(0x44A00000 + x, payload_bytes)
#     
#     data = axil0_ram.read(x, dut.BUS_WIDTH.value)
#     
#     # axil0_ram.hexdump(x, dut.BUS_WIDTH.value, prefix="RAM_")
#   
#     assert data == payload_bytes, "Data written to RAM does not match read data."
#     
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     await axil_master.write(0x44A10000 + x, payload_bytes)
#     
#     data = axil1_ram.read(x, dut.BUS_WIDTH.value)
#     
#     # axil1_ram.hexdump(x, dut.BUS_WIDTH.value, prefix="RAM_")
#   
#     assert data == payload_bytes, "Data written to RAM does not match read data."
#     
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     await axil_master.write(0x44A20000 + x, payload_bytes)
#     
#     data = axil2_ram.read(x, dut.BUS_WIDTH.value)
#     
#     # axil_ram.hexdump(x, dut.BUS_WIDTH.value, prefix="RAM_")
#   
#     assert data == payload_bytes, "Data written to RAM does not match read data."
#     
#     
# # Function: increment_test_random_write
# # Coroutine that is identified as a test routine. Read data from the device at the proper address and region.
# #
# # Parameters:
# #   dut - Device under test passed from cocotb.
# @cocotb.test()
# async def increment_test_random_write(dut):
# 
#   start_clock(dut)
# 
#   axil_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "s_axi"), dut.aclk, dut.arstn, False)
#   
#   axil0_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi0"), dut.aclk, dut.arstn, False, 65536)
#   axil1_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi1"), dut.aclk, dut.arstn, False, 65536)
#   axil2_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi2"), dut.aclk, dut.arstn, False, 65536)
#   
#   axil_master.write_if.w_channel.set_pause_generator(random_bool())
#   
#   await reset_dut(dut)
# 
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     await axil_master.write(0x44A00000 + x, payload_bytes)
#     
#     data = axil0_ram.read(x, dut.BUS_WIDTH.value)
#     
#     # axil_ram.hexdump(x, dut.BUS_WIDTH.value, prefix="RAM_")
#   
#     assert data == payload_bytes, "Data written to RAM does not match read data."
#     
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     await axil_master.write(0x44A10000 + x, payload_bytes)
#     
#     data = axil1_ram.read(x, dut.BUS_WIDTH.value)
#     
#     # axil_ram.hexdump(x, dut.BUS_WIDTH.value, prefix="RAM_")
#   
#     assert data == payload_bytes, "Data written to RAM does not match read data."
#     
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     await axil_master.write(0x44A20000 + x, payload_bytes)
#     
#     data = axil2_ram.read(x, dut.BUS_WIDTH.value)
#     
#     # axil_ram.hexdump(x, dut.BUS_WIDTH.value, prefix="RAM_")
#   
#     assert data == payload_bytes, "Data written to RAM does not match read data."
#     
# 
# # Function: increment_test_random_ready_write_data(dut):
# # Coroutine that is identified as a test routine.
# #
# # Parameters:
# #   dut - Device under test passed from cocotb.
# @cocotb.test()
# async def increment_test_random_write_address(dut):
# 
#   start_clock(dut)
# 
#   axil_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "s_axi"), dut.aclk, dut.arstn, False)
#   
#   axil0_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi0"), dut.aclk, dut.arstn, False, 65536)
#   axil1_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi1"), dut.aclk, dut.arstn, False, 65536)
#   axil2_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi2"), dut.aclk, dut.arstn, False, 65536)
#   
#   axil0_ram.write_if.aw_channel.set_pause_generator(random_bool())
#   axil1_ram.write_if.aw_channel.set_pause_generator(random_bool())
#   axil2_ram.write_if.aw_channel.set_pause_generator(random_bool())
# 
#   await reset_dut(dut)
# 
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     await axil_master.write(0x44A00000 + x, payload_bytes)
#     
#     data = axil0_ram.read(x, dut.BUS_WIDTH.value)
#     
#     # axil_ram.hexdump(x, dut.BUS_WIDTH.value, prefix="RAM_")
#   
#     assert data == payload_bytes, "Data written to RAM does not match read data."
#     
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     await axil_master.write(0x44A10000 + x, payload_bytes)
#     
#     data = axil1_ram.read(x, dut.BUS_WIDTH.value)
#     
#     # axil_ram.hexdump(x, dut.BUS_WIDTH.value, prefix="RAM_")
#   
#     assert data == payload_bytes, "Data written to RAM does not match read data."
#     
#   for x in range(0, 65536, dut.BUS_WIDTH.value):
#     payload_bytes = x.to_bytes(dut.BUS_WIDTH.value, "little")
#     
#     await axil_master.write(0x44A20000 + x, payload_bytes)
#     
#     data = axil2_ram.read(x, dut.BUS_WIDTH.value)
#     
#     # axil_ram.hexdump(x, dut.BUS_WIDTH.value, prefix="RAM_")
#   
#     assert data == payload_bytes, "Data written to RAM does not match read data."
# 
# # Function: increment_test_out_of_dec_read_address(dut):
# # Coroutine that is identified as a test routine.
# #
# # Parameters:
# #   dut - Device under test passed from cocotb.
# @cocotb.test()
# async def increment_test_out_of_dec_read_address(dut):
# 
#   start_clock(dut)
# 
#   axil_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "s_axi"), dut.aclk, dut.arstn, False)
#   
#   axil0_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi0"), dut.aclk, dut.arstn, False, 65536)
#   axil1_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi1"), dut.aclk, dut.arstn, False, 65536)
#   axil2_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi2"), dut.aclk, dut.arstn, False, 65536)
#   
#   # axil0_ram.write_if.aw_channel.set_pause_generator(random_bool())
#   # axil1_ram.write_if.aw_channel.set_pause_generator(random_bool())
#   # axil2_ram.write_if.aw_channel.set_pause_generator(random_bool())
#   # axil3_ram.write_if.aw_channel.set_pause_generator(random_bool())
# 
#   await reset_dut(dut)
# 
#   for x in range(0, 64, dut.BUS_WIDTH.value):
#     data = await axil_master.read(0x44A40000 + x, dut.BUS_WIDTH.value)
#     
#     # axil_ram.hexdump(x, dut.BUS_WIDTH.value, prefix="RAM_")
#   
#     assert data.data == (int(0xA5).to_bytes(length = 1, byteorder='little') * dut.BUS_WIDTH.value), "Response is not the expected invalid address response."
#     assert data.resp == 3, "Response is not the expected invalid address response."
#     
# # Function: increment_test_random_out_of_dec_read_address(dut):
# # Coroutine that is identified as a test routine.
# #
# # Parameters:
# #   dut - Device under test passed from cocotb.
# @cocotb.test()
# async def increment_test_random_out_of_dec_read_address(dut):
# 
#   start_clock(dut)
# 
#   axil_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "s_axi"), dut.aclk, dut.arstn, False)
#   
#   axil0_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi0"), dut.aclk, dut.arstn, False, 65536)
#   axil1_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi1"), dut.aclk, dut.arstn, False, 65536)
#   axil2_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi2"), dut.aclk, dut.arstn, False, 65536)
#   
#   axil_master.read_if.ar_channel.set_pause_generator(random_bool())
# 
#   await reset_dut(dut)
# 
#   for x in range(0, 64, dut.BUS_WIDTH.value):
#     data = await axil_master.read(0x44A40000 + x, dut.BUS_WIDTH.value)
#     
#     # axil_ram.hexdump(x, dut.BUS_WIDTH.value, prefix="RAM_")
#   
#     assert data.data == (int(0xA5).to_bytes(length = 1, byteorder='little') * dut.BUS_WIDTH.value), "Response is not the expected invalid address response."
#     assert data.resp == 3, "Response is not the expected invalid address response."
# 
# # Function: increment_test_out_of_dec_write_address(dut):
# # Coroutine that is identified as a test routine.
# #
# # Parameters:
# #   dut - Device under test passed from cocotb.
# @cocotb.test()
# async def increment_test_out_of_dec_write_address(dut):
# 
#   start_clock(dut)
# 
#   axil_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "s_axi"), dut.aclk, dut.arstn, False)
#   
#   axil0_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi0"), dut.aclk, dut.arstn, False, 65536)
#   axil1_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi1"), dut.aclk, dut.arstn, False, 65536)
#   axil2_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi2"), dut.aclk, dut.arstn, False, 65536)
#   
#   # axil0_ram.write_if.aw_channel.set_pause_generator(random_bool())
#   # axil1_ram.write_if.aw_channel.set_pause_generator(random_bool())
#   # axil2_ram.write_if.aw_channel.set_pause_generator(random_bool())
#   # axil3_ram.write_if.aw_channel.set_pause_generator(random_bool())
# 
#   await reset_dut(dut)
# 
#   for x in range(0, 64, dut.BUS_WIDTH.value):
#     data = await axil_master.write(0x44A40000 + x, (int(0xFF).to_bytes(length = 1, byteorder='little') * dut.BUS_WIDTH.value))
#     
#     # axil_ram.hexdump(x, dut.BUS_WIDTH.value, prefix="RAM_")
#   
#     assert data.resp == 3, "Response is not the expected invalid address response."
#     
# # Function: increment_test_random_out_of_dec_write_address(dut):
# # Coroutine that is identified as a test routine.
# #
# # Parameters:
# #   dut - Device under test passed from cocotb.
# @cocotb.test()
# async def increment_test_random_out_of_dec_write_address(dut):
# 
#   start_clock(dut)
# 
#   axil_master = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "s_axi"), dut.aclk, dut.arstn, False)
#   
#   axil0_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi0"), dut.aclk, dut.arstn, False, 65536)
#   axil1_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi1"), dut.aclk, dut.arstn, False, 65536)
#   axil2_ram = AxiLiteRam(AxiLiteBus.from_prefix(dut, "m_axi2"), dut.aclk, dut.arstn, False, 65536)
#   
#   axil_master.write_if.aw_channel.set_pause_generator(random_bool())
# 
#   await reset_dut(dut)
# 
#   for x in range(0, 64, dut.BUS_WIDTH.value):
#     data = await axil_master.write(0x44A40000 + x, (int(0xFF).to_bytes(length = 1, byteorder='little') * dut.BUS_WIDTH.value))
#     
#     # axil_ram.hexdump(x, dut.BUS_WIDTH.value, prefix="RAM_")
#   
#     assert data.resp == 3, "Response is not the expected invalid address response."

# Function: in_reset
# Coroutine that is identified as a test routine. This routine tests if device stays
# in unready state when in reset.
#
# Parameters:
#   dut - Device under test passed from cocotb.
@cocotb.test()
async def in_reset(dut):

    start_clock(dut)

    dut.arstn.value = 0

    await Timer(10, units="ns")

# Function: no_clock
# Coroutine that is identified as a test routine. This routine tests if no ready when clock is lost
# and device is left in reset.
#
# Parameters:
#   dut - Device under test passed from cocotb.
@cocotb.test()
async def no_clock(dut):

    dut.arstn.value = 0

    await Timer(10, units="ns")
