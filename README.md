# Hardware-Lamport-signature

Hardware implementation of a post-quantum cryptographic algorithm on an FPGA. The project implements the generation of a one-time signature using the Lamport signature scheme.

For generating signature, use sha-256 and custom communication interface

Implementation work for 32-bait input meassage.



# Setup

Raspberry Pi is connected by GPIO wires with FPGA. Python script running on RPi controls comunication.

![](photo/IMG_20261116_190311.jpg)



# Custom Interface

I make my own interface similar to SPI. Use three cable for send message form RPi to FPGA. 
-enable
-bit
-clk
RPi generates the clock signal and sends data one bit at a time, which recive FPGA

FPGA uses a similar interface to transmit output data back to the Raspberry Pi.


# sha-256
Implementation have two sha-256 algorythm.
Standard and pipelined

# Implementation Statistics

I make it, on evaluation board Elbert S7, with Spatan 7 S50 chip. And take 70% resources on chip

![](photo/fpga_stats.png)

# Formalization
Project is referenced example for mathematic formalization technics in Agda, make by Formal Foundry company.

![](photo/unnamed.webp)



# Known Issues
Implementation have small problem.
Output is for reversed hash message and dont work for first and two last bits signature
