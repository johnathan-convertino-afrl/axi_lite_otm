# AXI Lite One To Many Router
### Route one master to many slave cores.
---

![image](docs/manual/img/AFRL.png)

---

  author: Jay Convertino   
  
  date: 2025.12.16
  
  details: AXI Lite router one master to many slave cores.
  
  license: MIT   
   
  Actions:  

  [![Lint Status](../../actions/workflows/lint.yml/badge.svg)](../../actions)  
  [![Manual Status](../../actions/workflows/manual.yml/badge.svg)](../../actions)  
  
---

### Version
#### Current
  - V1.0.0 - initial release

#### Previous
  - none

### DOCUMENTATION
  For detailed usage information, please navigate to one of the following sources. They are the same, just in a different format.

  - [axi_lite_otm.pdf](docs/manual/axi_lite_otm.pdf)
  - [github page](https://johnathan-convertino-afrl.github.io/axi_lite_otm/)

### PARAMETERS

 *   ADDRESS_WIDTH    : Width of the AXI LITE address port in bits.
 *   BUS_WIDTH        : Width of the AXI LITE bus data port in bytes.
 *   TIMEOUT_BEATS    : Number of beats of the clock to wait till timout a connection if the data path isn't ready.
 *   SLAVES           : Number of slave devices connected
 *   SLAVE_ADDRESS    : Array of Addresses for each slave (0 = slave 0 and so on).
 *   SLAVE_REGION     : Region for the address that is valid for the SLAVE ADDRESS.

### COMPONENTS
#### SRC

* axi_lite_otm.v
* invalid_addr_check.v

#### TB

* tb_cocotb.py
* tb_cocotb.v
  
### FUSESOC

* fusesoc_info.core created.
* Simulation uses icarus to run data through the core.

#### Targets

* RUN WITH: (fusesoc run --target=sim VENDER:CORE:NAME:VERSION)
  - default (for IP integration builds)
  - lint
  - sim
  - sim_cocotb
