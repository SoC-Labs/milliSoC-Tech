# milliSoC Technology Repository

This repository contains the RTL, configured Arm IP, generated integration
components, file lists, and supporting tooling for the milliSoC reference
platform. It is the hardware submodule used by the parent milliSoC project.

milliSoC is a modular, reusable System-on-Chip suitable for real-time edge
applications and AI-accelerator research. The implementation in this
repository combines application and real-time processors, shared memory,
accelerator interfaces, DMA, debug, interrupts, peripherals, and external
memory interfaces.

## System architecture

The top-level RTL integration is
[`logical/millisoc_system/millisoc_system.sv`](logical/millisoc_system/millisoc_system.sv).
Its major components are:

- **Cortex-M85 application processor** in
  [`logical/millisoc_subsystems/millisoc_cpu_subsystem/CM85/`](logical/millisoc_subsystems/millisoc_cpu_subsystem/CM85/),
  providing the configurable M-class compute subsystem, instruction/data
  tightly coupled memories, caches, and an AXI system bus connection.
- **Cortex-R5 real-time processor** in
  [`logical/millisoc_subsystems/millisoc_rt_cpu_subsystem/CR5/`](logical/millisoc_subsystems/millisoc_rt_cpu_subsystem/CR5/),
  providing the real-time processor and system-master integration.
- **Ethos-U85 AI accelerator** through
  [`logical/millisoc_subsystems/millisoc_ai_subsystem/millisoc_ai_subsystem.sv`](logical/millisoc_subsystems/millisoc_ai_subsystem/millisoc_ai_subsystem.sv),
  with APB control and AXI data interfaces to local SRAM and external memory.
- **NIC-400 interconnect** for the main and peripheral address domains.
- **DMA-350** for high-bandwidth system-memory transfers.
- **Shared SRAM** through the AXI SRAM wrapper and SIE-300 SRAM controller.
- **MHU-320AE** subsystems for M/R-class interprocessor communication.
- **AHB QSPI flash controller** for non-volatile boot and application storage.
- **Boot ROM** for initial R5 execution.
- **M-class and R-class peripheral subsystems**, including UART, timers,
  GPIO, RTC, watchdog, SPI, VIC routing, and MHU connections.
- **CoreSight and SoC-400 debug infrastructure** for processor and system
  debugging.

The Cortex-M55 integration remains in
[`logical/millisoc_subsystems/millisoc_cpu_subsystem/CM55/`](logical/millisoc_subsystems/millisoc_cpu_subsystem/CM55/)
as an alternative processor source. The current default configuration targets
the Cortex-M85.

## Address map and bus configuration

The authoritative interconnect configuration and memory maps are maintained
under [`socrates/`](socrates/) and
[`socrates_config/`](socrates_config/). The generated NIC-400 reports and
memory-map output are under:

- [`socrates/nic400_millisoc_main/`](socrates/nic400_millisoc_main/)
- [`socrates/nic400_Rx_peripheral/`](socrates/nic400_Rx_peripheral/)

Changes to the system address map must be kept consistent across this RTL
repository, the parent project memory-map configuration, firmware linker
scripts, and simulation testbenches.

## Repository layout

- [`logical/millisoc_system/`](logical/millisoc_system/) - top-level system
  RTL integration.
- [`logical/millisoc_subsystems/`](logical/millisoc_subsystems/) - CPU,
  AI, SRAM, clock, reset, control, peripheral, and debug subsystems.
- [`logical/millisoc_chip_pads/`](logical/millisoc_chip_pads/) - chip-pad
  wrappers and generic simulation PHY.
- [`logical/memory_integrations/`](logical/memory_integrations/) - generic
  TCM, SRAM, and single-port-RAM integrations.
- [`logical/ahb_qspi/`](logical/ahb_qspi/) - AHB/QSPI flash controller.
- [`logical/sldma350_tech/`](logical/sldma350_tech/) - DMA-350 integration
  and configuration.
- [`logical/ethos_u85/`](logical/ethos_u85/) - generated/configured Ethos-U85
  RTL.
- [`logical/nic400_millisoc_main/`](logical/nic400_millisoc_main/) and
  [`logical/nic400_Rx_peripheral/`](logical/nic400_Rx_peripheral/) -
  configured main and peripheral NIC-400 interconnect RTL.
- [`logical/mhu320ae_mx/`](logical/mhu320ae_mx/) and
  [`logical/mhu320ae_rt/`](logical/mhu320ae_rt/) - MHU-320AE message units.
- [`logical/sie300/`](logical/sie300/) - SIE-300 SRAM control integration.
- [`logical/soc400/`](logical/soc400/) - CoreSight SoC-400 integration.
- [`flist/`](flist/) - top-level and IP file lists for synthesis and
  simulation.
- [`socrates/`](socrates/) - configured IP and SoC integration sources.
- [`tools/`](tools/) - scripts for configuring and building Arm IP components.

Generated RTL under directories such as `logical/ethos_u85/`,
`logical/nic400_*`, `logical/sldma350_tech/`, and `logical/soc400/` should
normally be treated as build outputs. Regenerate it from the configured source
rather than editing generated files directly.

## File lists

The parent project imports the repository through:

- [`flist/millisoc_top.flist`](flist/millisoc_top.flist) - synthesizable
  milliSoC RTL and IP dependencies.
- [`flist/millisoc_BEHAV.flist`](flist/millisoc_BEHAV.flist) - behavioral
  memory and simulation support.
- [`flist/IP/`](flist/IP/) - individual Arm and third-party IP file lists.

File lists depend on environment variables populated by the parent project's
`set_env.sh`, in particular `SOCLABS_MILLISOC_TECH_DIR`,
`ARM_IP_LIBRARY_PATH`, and the component-specific `SOCLABS_*` variables.

## Generating IP

The repository makefile provides targets for its licensed/configurable IP:

```sh
make build_u85
make build_nic400
make build_nic400_periph
make build_cmsdk
make build_dma350
make build_mhu
make build_soc400
make build_sram_ctrl
```

Requirements depend on the selected target:

- a licensed Arm IP library available through `ARM_IP_LIBRARY_PATH`;
- Arm Socrates for configured NIC-400, CMSDK, and other Socrates components;
- the DMA-350 and SIE-300 source/generation environments;
- `Perl 5.36+` and `Python 3.7+` for Ethos-U85 generation.

Run these targets from a source environment established with the parent
project's `set_env.sh`. Do not execute `set_env.sh`; source it.

## Integration notes

When extending or modifying this repository:

- keep processor, interconnect, peripheral, firmware, and testbench address
  maps synchronized;
- distinguish M85, R5, accelerator, and DMA AXI/AHB access ports;
- preserve reset, clock-enable, wakeup, and CPUWAIT conventions;
- verify interrupt routing through the implemented VIC/SoC-interrupt topology;
- inspect bus monitors and generated memory maps after interconnect changes;
- keep extension points in the top-level system separate from
  implementation-specific accelerator IP.

## Licensing

This repository contains integration code and generated/configured components
that may be subject to Arm Academic Access or other Arm and third-party
licensing terms. Licensed Arm IP is not included in a usable form unless its
licensed source library is present in the build environment.
