TPU Systolic Array (4×4) – Verilog Implementation

Overview



This project implements a 4×4 TPU-style systolic array in Verilog for matrix multiplication using FIFO-based data streaming and a centralized control unit.

The design closely follows the architectural principles used in Google’s TPU: data is streamed through queues into a systolic array of processing elements (PEs), enabling high throughput and pipelined MAC operations.



main

│

├── tpu-top

│   └── TPU\_top.v

│

└── dut

&nbsp;   │

&nbsp;   ├── matrix-to-fifo-mapper

&nbsp;   │   └── matrix\_to\_fifo\_mapper.v

&nbsp;   │

&nbsp;   ├── sync-fifo

&nbsp;   │   └── sync\_fifo.v

&nbsp;   │

&nbsp;   ├── control-unit

&nbsp;   │   └── systolic\_control\_unit.v

&nbsp;   │

&nbsp;   └── systolic-array

&nbsp;       │

&nbsp;       ├── processing-element

&nbsp;       │   └── pe.v

&nbsp;       │

&nbsp;       └── systolic\_array.v



