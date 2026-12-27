# Models that share a firmware

[All models](README.md)

QNAP ships one firmware file for several models. The name is the one its file
starts with, so models in one row install exactly the same file. The firmware
picks the settings for each board when it starts.

The same file does not mean the same hardware: CPU, bays and network can differ.

Version 6 beta: whether QTS or QuTS hero 6 had a public beta for it on 27 December
2026. "not yet" means only that; "-" is a firmware without full updates, or another system (QES).

| Firmware file | Version 6 beta | Architecture | Models | CPUs |
|---|---|---|---|---|
| ES-DUAL | - | x86_64 | ES1640dc, ES1640dc v2, ES1686Adc, ES1686dc, ES1686dc R2, ES2486AFdc, ES2486dc | Intel Xeon E5-2400 v2 family Intel Xeon 6-core E5-2420 v2 (15M Cache, 2.20GHz) / Intel Xeon D-2142IT 8-core 1.90 GHz per controller / Intel Xeon D-2123IT 4-core 2.20 GHz per controller / Intel Xeon D-2142IT 8-core 1.90 GHz |
| HS-210 | - | armv5 | HS-210 | ARM 1.6 GHz |
| HS-251 | - | x86_64 | HS-251, HS-251+ | Intel Celeron 2.41GHz dual-core / Intel Celeron J1900 4-core 2.0 GHz |
| IS-400 | - | x86_64 | IS-400 Pro | Intel Celeron 1.1 GHz, 2 cores |
| QAI-X90 | yes | x86_64 | QAI-h1290FX | AMD EPYC 7302P 16-core/32-thread |
| SS-1279U | - | x86_64 | SS-EC1279U-SAS-RP | Intel Xeon E3-1245 v2 4-core 3.4 GHz |
| SS-1879U | - | x86_64 | SS-EC1879U-SAS-RP | Intel Xeon E3-1245 v2 4-core 3.4 GHz |
| SS-2479U | - | x86_64 | SS-EC2479U-SAS-RP | Intel Xeon E3-1245 v2 4-core 3.4 GHz |
| SS-439 | - | x86 | SS-439 Pro | Intel Atom 1.60 GHz |
| SS-839 | - | x86 | SS-839 Pro | Intel Atom 1.60 GHz |
| TAS-X68 | - | armv7 | TAS-168, TAS-268 | ARM 1.1 GHz dual-core |
| TS-1079 | - | x86_64 | TS-1079 Pro | Intel Core i3-2120 3.30 GHz, 2 cores |
| TS-110 | - | armv5 | TS-110 | Marvell 800 MHz |
| TS-112 | - | armv5 | TS-112, TS-112P | Marvell 1.2 GHz / ARM 1.6 GHz |
| TS-119 | - | armv5 | TS-119, TS-119P II, TS-119P+ | Marvell 1.2 GHz / Marvell 2.0 GHz / Marvell 1.6 GHz |
| TS-120 | - | armv5 | TS-120 | Marvell 1.6 GHz |
| TS-121 | - | armv5 | TS-121 | Marvell 2.0 GHz |
| TS-1269U | - | x86_64 | TS-1269U-RP | Intel Atom 2.13 GHz, 2 cores |
| TS-1270U | - | x86_64 | TS-1270U-RP | Intel Celeron 2.4 GHz, 2 cores (2.1 GHz in the 2013 manual) |
| TS-1279U | - | x86_64 | TS-1279U-RP, TS-EC1279U-RP, TS-EC1279U-SAS-RP | Intel Core i3 3.30 GHz, 2 cores / Intel Xeon 3.20 GHz, 4 cores / Quad Core Intel Xeon E3-1245 v2 3.4 GHz |
| TS-131P_231P_431P_X31+_X31K | - | armv7 | TS-131K, TS-131P, TS-231+, TS-231K, TS-231P, TS-431+, TS-431K, TS-431P | Annapurna Alpine AL214, 4-core, 1.7GHz / Annapurna Alpine AL212, 2-core, 1.7GHz / Annapurna Alpine AL-212 dual-core 1.4GHz |
| TS-1679U | - | x86_64 | TS-1679U-RP, TS-EC1679U-RP, TS-EC1679U-SAS-RP | Intel Core i3 3.30 GHz, 2 cores / Intel Xeon 3.20 GHz, 4 cores / Quad Core Intel Xeon E3-1245 v2 3.4 GHz |
| TS-210 | - | armv5 | TS-210 | Marvell 800 MHz |
| TS-212 | - | armv5 | TS-212, TS-212-E, TS-212P | Marvell 1.2 GHz / Marvell 1.6 GHz / ARM 1.6 GHz |
| TS-219 | - | armv5 | TS-219, TS-219P, TS-219P II, TS-219P+ | Marvell 6281 1.2GHz / Marvell 1.2 GHz / Marvell 2.0 GHz / Marvell 1.6 GHz |
| TS-220 | - | armv5 | TS-220 | Marvell 1.6 GHz |
| TS-221 | - | armv5 | TS-221 | Marvell 2.0 GHz |
| TS-239 | - | x86 | TS-239 Pro | Intel Atom 1.60 GHz |
| TS-239PROII | - | x86_64 | TS-239 Pro II | Intel Atom 1.66 GHz |
| TS-239PROII+ | - | x86_64 | TS-239 Pro II+ | Intel Atom 1.80 GHz, 1 core |
| TS-259 | - | x86_64 | TS-259 Pro, TS-259 Pro+ | Intel Atom 1.66 GHz, 2 cores / Intel Atom 1.80 GHz, 2 cores |
| TS-269 | - | x86_64 | TS-269 Pro, TS-269L | Intel Atom D2700 2.13 GHz, 2 cores / Intel Atom 1.86 GHz, 2 cores |
| TS-269H | - | x86_64 | TS-269H | Intel ATOM 1.6GHz (Dual-Core) |
| TS-410 | - | armv5 | TS-410 | Marvell 800 MHz |
| TS-410U | - | armv5 | TS-410U | Marvell 800 MHz |
| TS-412 | - | armv5 | TS-412 | Marvell 1.2 GHz |
| TS-412U | - | armv5 | TS-412U | Marvell 1.2 GHz |
| TS-419P | - | armv5 | TS-419P, TS-419P II, TS-419P+ | Marvell 1.2 GHz / Marvell 2.0 GHz / Marvell 1.6 GHz |
| TS-419U | - | armv5 | TS-419U, TS-419U II, TS-419U+ | Marvell 1.2 GHz / Marvell 2.0 GHz / Marvell 1.6 GHz |
| TS-420 | - | armv5 | TS-420 | Marvell 1.6 GHz |
| TS-420U | - | armv5 | TS-420U | Marvell 1.6 GHz |
| TS-421 | - | armv5 | TS-421 | Marvell 2.0 GHz |
| TS-421U | - | armv5 | TS-421U | Marvell 2.0 GHz |
| TS-432XEU | not yet | aarch64 | TS-432XeU | Annapurna Alpine Quad-core ARM Cortex-A57 1.70GHz |
| TS-439 | - | x86 | TS-439 Pro | Intel Atom N270 1.60 GHz |
| TS-439PROII | - | x86_64 | TS-439 Pro II | Intel Atom D410 1.66 GHz |
| TS-439PROII+ | - | x86_64 | TS-439 Pro II+ | Intel Atom 1.80 GHz, 1 core |
| TS-459 | - | x86_64 | TS-459 Pro, TS-459 Pro II, TS-459 Pro+ | Intel Atom D510 1.66 GHz, 2 cores / Intel Atom 1.80 GHz, 2 cores / Intel Atom D525 1.80 GHz, 2 cores |
| TS-469 | - | x86_64 | TS-469 Pro, TS-469L | Intel Atom 2.13 GHz, 2 cores / Intel Atom D2700 2.13 GHz, 2 cores |
| TS-469U | - | x86_64 | TS-469U-RP, TS-469U-SP | Intel Atom 2.13 GHz, 2 cores |
| TS-470 | - | x86_64 | TS-470, TS-470 Pro | Intel Celeron G550 2.6 GHz, 2 cores / Intel Core i3-3220 3.3 GHz Dual-core |
| TS-470U | - | x86_64 | TS-470U-RP, TS-470U-SP | Intel Celeron 2.7 GHz, 2 cores |
| TS-509 | - | x86_64 | TS-509 Pro | Intel Celeron 1.60 GHz |
| TS-531P | - | armv7 | TS-531P | Annapurna Alpine AL-314 Quad-core 1.4 GHz Cortex-A15 |
| TS-559 | - | x86_64 | TS-559 Pro, TS-559 Pro II, TS-559 Pro+ | Intel Atom 1.66 GHz, 2 cores / Intel Atom 1.80 GHz, 2 cores |
| TS-569 | - | x86_64 | TS-569 Pro, TS-569L | Intel Atom 2.13 GHz, 2 cores |
| TS-639 | - | x86 | TS-639 Pro | Intel Atom 1.60 GHz |
| TS-659 | - | x86_64 | TS-659 Pro, TS-659 Pro II, TS-659 Pro+ | Intel Atom 1.66 GHz, 2 cores / Intel Atom 1.80 GHz, 2 cores |
| TS-669 | - | x86_64 | TS-669 Pro, TS-669L | Intel Atom 2.13 GHz, 2 cores |
| TS-670 | - | x86_64 | TS-670, TS-670 Pro | Intel 2.6GHz Dual-core / Intel Core i3-3220 3.3 GHz Dual-core |
| TS-809 | - | x86_64 | TS-809 Pro | Intel Core 2 Duo 2.80 GHz |
| TS-809U | - | x86_64 | TS-809U-RP | Intel Core 2 Duo 2.80 GHz |
| TS-859 | - | x86_64 | TS-859 Pro, TS-859 Pro+ | Intel Atom 1.66 GHz, 2 cores / Intel Atom 1.80 GHz, 2 cores |
| TS-859U | - | x86_64 | TS-859U-RP, TS-859U-RP+ | Intel Atom 1.66 GHz, 2 cores / Intel Atom 1.80 GHz, 2 cores |
| TS-869 | - | x86_64 | TS-869 Pro, TS-869L | Intel Atom D2700 2.13 GHz, 2 cores / Intel Atom 2.13 GHz, 2 cores |
| TS-869U | - | x86_64 | TS-869U-RP | Intel Atom 2.13 GHz, 2 cores |
| TS-870 | - | x86_64 | TS-870, TS-870 Pro | Intel 2.6GHz Dual-core / Intel Core i3-3220 3.3 GHz Dual-core |
| TS-870U | - | x86_64 | TS-870U-RP | Intel Celeron 2.4 GHz, 2 cores (2.1 GHz in the 2013 manual) |
| TS-879 | - | x86_64 | TS-879 Pro | Intel Core i3-2120 3.30 GHz, 2 cores |
| TS-879U | - | x86_64 | TS-879U-RP, TS-EC879U-RP | Intel Core i3 3.30 GHz, 2 cores / Intel Xeon 3.20 GHz, 4 cores |
| TS-X28 | - | armv7 | TS-128, TS-228 | ARM v7 1.1 GHz Dual-core |
| TS-X28A | not yet | aarch64 | TS-128A, TS-130, TS-228A | Realtek RTD1295 4-core 1.4GHz |
| TS-X31 | - | armv7 | TS-131, TS-231, TS-431 | Freescale ARM v7 Cortex -A9 dual-core 1.2GHz |
| TS-X31P2 | - | armv7 | TS-231P2, TS-431P2 | Annapurna Alpine AL314 32-bit ARM Cortex-A15 4-core 1.7GHz |
| TS-X31P3 | - | armv7 | TS-231P3, TS-431P3 | Annapurna Alpine AL314, 4-core, 1.7GHz |
| TS-X31U | - | armv7 | TS-431U | Freescale ARM Cortex-A9 dual-core 1.2GHz with hardware encryption engine |
| TS-X31X | - | armv7 | TS-431KX, TS-431X, TS-431X2, TS-431X3, TS-531X, TS-831X | Annapurna Alpine AL214, 4-core, 1.7GHz / Annapurna Alpine AL212 2-core 1.7 GHz / Annapurna Alpine AL314 32-bit ARM Cortex-A15 4-core 1.7GHz / Annapurna Alpine AL314, 4-core, 1.7GHz / Annapurna Alpine AL-314 Quad-core 1.7GHz ARM Cortex-A15 (Newly upgraded from 1.4 GHz) / Annapurna Alpine AL-314 Quad-core 1.7 GHz Cortex-A15 (Newly upgraded from 1.4 GHz) |
| TS-X31XU | - | armv7 | TS-431XU, TS-431XU-RP, TS-431XeU, TS-831XU, TS-831XU-RP, TS-1231XU, TS-1231XU-RP | Annapurna Alpine AL-314 Quad-Core 1.7 GHz ARM Cortex-A15 / Annapurna Alpine AL314 32-bit ARM Cortex-A15 4-core 1.7GHz |
| TS-X32 | not yet | aarch64 | TS-332X, TS-432X, TS-632X, TS-832PX, TS-832X, TS-932PX, TS-932X | Annapurna Alpine AL324 64-bit ARM Cortex-A57 4-core 1.7GHz / Annapurna Alpine AL524, 4-core, 2.0GHz / Annapurna Alpine AL324 ARM Cortex-A57 4-core 1.7GHz |
| TS-X32U | not yet | aarch64 | TS-432PXU, TS-432PXU-RP, TS-432XU, TS-432XU-RP, TS-832PXU, TS-832PXU-RP, TS-832XU, TS-832XU-RP, TS-1232PXU-RP, TS-1232XU, TS-1232XU-RP | Annapurna Alpine AL324 64-bit ARM Cortex-A57 4-core 1.7GHz / Annapurna Alpine AL324 ARM Cortex-A57 4-core 1.7GHz |
| TS-X33U | not yet | aarch64 | TS-433eU | ARM 4-core Cortex-A55 2.0GHz |
| TS-X33_216G | not yet | aarch64 | TS-133, TS-216G, TS-233, TS-433 | ARM 4-core Cortex-A55 1.8GHz / ARM 4-core Cortex-A55 2.0GHz |
| TS-X35 | not yet | armv7 | TS-1635 | Annapurna Alpine AL-514 quad-core 1.7 GHz ARM Cortex-A15 |
| TS-X35A | not yet | aarch64 | TS-1635AX | Marvell ARMADA 8040 ARMv8 Cortex-A72 4-core 1.6 GHz |
| TS-X35EU | not yet | aarch64 | TS-435XeU | Marvell OCTEON TX2 CN9130 / CN9131 ARMv8 Cortex-A72 4-core 2.2GHz |
| TS-X42 | not yet | aarch64 | TS-AI642 | 8-core ARM Cortex 64-bit ( 4-core Cortex-A76 2.2 GHz + 4-core Cortex-A55 1.8 GHz ) |
| TS-X51 | not yet | x86_64 | TS-251, TS-251+, TS-251C, TS-351, TS-451, TS-451+, TS-451S, TS-651, TS-851 | Intel Celeron 2.41GHz dual-core / Intel Celeron J1900 4-core/4-thread / Intel Celeron J1800 2-core/2-thread |
| TS-X51A | not yet | x86_64 | TS-251A, TS-451A | Intel Celeron N3060 dual-core 1.6GHz |
| TS-X51B | not yet | x86_64 | TS-251B | Intel Celeron J3355 2-core 2.0 GHz |
| TS-X51DU | not yet | x86_64 | TS-451DeU, TS-453DU, TS-453DU-RP, TS-853DU-RP, TS-1253DU-RP | Intel Celeron J4025 2-core/2-thread / Intel Celeron J4125 4-core/4-thread |
| TS-X51U | - | x86_64 | TS-451U | Dual-core Intel Celeron 2.41GHz |
| TS-X53 | - | x86_64 | IS-453S, TS-253 Pro, TS-453 Pro, TS-453mini, TS-653 Pro, TS-853 Pro | Intel Atom quad-core 1.91GHz / Intel Celeron 2.0GHz quad-core / Quad-core Intel Celeron 2.0GHz |
| TS-X53A | - | x86_64 | TBS-453A, TS-253A, TS-453A, TS-653A, TS-853A | Intel Celeron N3150 quad-core 1.6GHz / Intel Celeron N3150/N3160 1.6 GHz quad-core |
| TS-X53B | not yet | x86_64 | TS-253B, TS-253Be, TS-453B, TS-453BT3, TS-453Be, TS-453Bmini, TS-653B | Intel Celeron J3455 4-core 1.5 GHz / Intel Celeron J3455 4-core/4-thread |
| TS-X53BU | not yet | x86_64 | TS-453BU, TS-453BU-RP, TS-853BU, TS-853BU-RP, TS-1253BU, TS-1253BU-RP | Intel Celeron J3455 4-core 1.5 GHz |
| TS-X53D | yes | x86_64 | HS-453DX, TBS-453DX, TS-251D, TS-253D, TS-451D2, TS-453D, TS-653D | Intel Celeron J4115 4-core/4-thread / Intel Celeron J4025/J4005 2-core/2-thread / Intel Celeron J4125 4-core/4-thread / Intel Celeron J4025 2-core/2-thread |
| TS-X53E | yes | x86_64 | TS-253E, TS-453E | Intel Celeron J6412 4-core/4-thread |
| TS-X53S | - | x86_64 | TS-453S Pro, TS-853S Pro | Intel Celeron 2.0GHz quad-core |
| TS-X53U | - | x86_64 | TS-453U, TS-453U-RP, TS-853U, TS-853U-RP, TS-1253U, TS-1253U-RP | Quad-core Intel Celeron 2.0GHz |
| TS-X55 | yes | x86_64 | TS-855X, TS-1655 | Intel Atom C5125 8-core , 2.8GHz |
| TS-X55U | yes | x86_64 | TS-855eU, TS-855eU-RP, TS-h1655XeU-RP | Intel Atom C5125 8-core , 2.8GHz |
| TS-X63U | not yet | x86_64 | TS-463U, TS-463U-RP, TS-463XU, TS-463XU-RP, TS-863U, TS-863U-RP, TS-863XU, TS-863XU-RP, TS-1263U, TS-1263U-RP, TS-1263XU, TS-1263XU-RP | AMD G-Series GX-420MC 4-core 2.0 GHz |
| TS-X64 | yes | x86_64 | HS-264, TBS-464, TS-262, TS-262A, TS-264, TS-364, TS-462, TS-462A, TS-464, TS-664 | Intel Celeron N5105 4-core/4-thread / Intel Celeron N4505 2-core/2-thread / Intel Celeron N5095 4-core/4-thread |
| TS-X64U | yes | x86_64 | TS-464U, TS-464U-RP, TS-464eU, TS-864eU, TS-864eU-RP, TS-1264U-RP | Intel Celeron N5095 4-core/4-thread |
| TS-X65 | yes | x86_64 | TBS-465X, TS-h865 | Intel N150 4-core/4-thread |
| TS-X65U | yes | x86_64 | TS-h665U, TS-h665U-RP, TS-h765eU, TS-h1065eU, TS-h1065eU-RP, TS-h1465U-RP | Intel 4-core / Intel Atom x7405C 4-core |
| TS-X66X | not yet | x86_64 | TS-h966TX | Intel Core i3 6-core |
| TS-X72 | yes | x86_64 | TVS-472XT, TVS-672N, TVS-672X, TVS-672XT, TVS-872N, TVS-872X, TVS-872XT | Intel Pentium Gold G5400T 2-core 3.1 GHz / Intel Core i3 / Intel Core i5 / Intel Core i3-8100T 4-core 3.1 GHz / Intel Core i5-8400T 6-core 1.7 GHz / Intel Core i7 |
| TS-X72U | yes | x86_64 | TVS-872XU, TVS-872XU-RP, TVS-972XU, TVS-972XU-RP, TVS-1272XU-RP, TVS-1672XU-RP, TVS-2472XU-RP | Intel Core i3-8100 4-core 3.6 GHz / Intel Core i5-8500 6-core 3.0 GHz |
| TS-X73A | yes | x86_64 | TS-473A, TS-673A, TS-873A, TS-h973AX | AMD Ryzen Embedded V1500B 4-core/8-thread 2.2 GHz |
| TS-X73AU | yes | x86_64 | TS-873AU, TS-873AU-RP, TS-873AeU, TS-873AeU-RP, TS-1273AU-RP, TS-1673AU-RP | AMD Ryzen Embedded V1500B 4-core/8-thread 2.2 GHz |
| TS-X73BXU | yes | x86_64 | TS-h673BXU, TS-h673BXU-RP, TS-h1073BXeU, TS-h1073BXeU-RP, TS-h1473BXU-RP, TS-h1873BXU-RP | AMD Ryzen Embedded V1780B 4-core/8-thread |
| TS-X73U | yes | x86_64 | TS-873U-RP, TS-1273U, TS-1273U-RP, TS-1673U-RP | AMD R-Series RX-421ND 4-core 2.1 GHz , Turbo Core to 3.4 GHz / AMD R-Series RX-421ND 4-core 2.1 GHz |
| TS-X74 | yes | x86_64 | TVS-h474, TVS-h674, TVS-h674T, TVS-h874, TVS-h874T | Intel Core i3-12100 4-core/8-thread / Intel Pentium Gold G7400 2-core/4-thread 3.7 GHz / Intel Core i5-12400 6-core/12-thread / Intel Core i9 16-core (8P+8E) /24-thread / Intel Core i7 12-core (8P+4E) /20-thread |
| TS-X74P | yes | x86_64 | TBS-h574TX | Intel Core i5-1235U, 10C (2P+8E)/12T, 4.4GHz / Intel Core i5-1340P/PE 12C(4P+8E)/16T / Intel Core i3-1320PE 8C(4P+4E)/12T |
| TS-X75 | yes | x86_64 | TVS-675 | ZhaoXin KX-U6580 8-core 2.5GHz |
| TS-X77 | yes | x86_64 | TS-677, TS-877, TS-1277, TS-1677X | AMD Ryzen 5 1600 6-core/12-thread 3.2 GHz / AMD Ryzen 7 1700 8-core/16-thread 3.0 GHz / AMD Ryzen 3 1200 4-core/4-thread 3.1 GHz |
| TS-X77AX | yes | x86_64 | TS-h1277AFX, TVS-h877AX, TVS-h1277AX, TVS-h1677AX | AMD Ryzen 7 9000 Series 8C/16T 3.8 GHz / AMD Ryzen 5 7000 series 6-core/12-thread |
| TS-X77AXU | yes | x86_64 | TS-h1077AFU, TS-h1277AXU-RP, TS-h1677AXU-RP, TS-h2477AXU-RP, TS-h3077AFU | AMD Ryzen 7 7000 series 8-core/16-thread / AMD Ryzen 5 7000 series 6-core/12-thread / AMD Ryzen 7 Pro 7000 series 8-core/16-thread |
| TS-X77U | yes | x86_64 | TS-877XU, TS-877XU-RP, TS-977XU, TS-977XU-RP, TS-1277XU-RP, TS-1677XU-RP, TS-2477XU-RP, TS-h977XU-RP, TS-h1277XU-RP, TS-h1677XU-RP, TS-h2477XU-RP | AMD Ryzen 3 1200 4-core/4-thread / AMD Ryzen 3 1200 4-core/4-thread 3.1 GHz , Turbo Core 3.4 GHz / AMD Ryzen 5 2600 6-core/12-thread / AMD Ryzen 7 2700 8-core/16-thread / AMD Ryzen 7 3700X 8-core/16-thread |
| TS-X80 | not yet | x86_64 | TS-EC880 Pro, TS-EC1080 Pro, TVS-EC880, TVS-EC1080, TVS-EC1080+ | Intel Xeon E3-1245 v3 3.4 GHz Quad Core / Intel Xeon E3-1245 v3 3.4 GHz Quad Core or above / TVS-EC1080-E3-16G：Intel Xeon E3-1245 v3 3.4 GHz Quad Core or above TVS-EC1080-E3-8G：Intel Xeon E3-1245 v3 3.4 GHz Quad Core or above TVS-EC1080-i3-8G：Intel Core i3-4150 3.5 GHz Dual Core |
| TS-X80U | not yet | x86_64 | TS-EC880U, TS-EC880U R2, TS-EC1280U, TS-EC1280U R2, TS-EC1680U, TS-EC1680U R2, TS-EC2480U, TS-EC2480U R2, TVS-EC1280U-SAS-RP, TVS-EC1280U-SAS-RP R2, TVS-EC1580MU-SAS-RP, TVS-EC1580MU-SAS-RP R2, TVS-EC1680U-SAS-RP, TVS-EC1680U-SAS-RP R2, TVS-EC2480U-SAS-RP, TVS-EC2480U-SAS-RP R2 | Intel Xeon E3-1200 v3 Family 3.4 GHz Quad Core / Intel Xeon E3-1245 v3 4-core 3.4 GHz , E3-1246 v3 4-core 3.5 GHz or a compatible E3-1200 v3 family / Intel Core i3-4150 2-core 3.5 GHz / Intel Xeon E3-1246 v3 Family 3.5 GHz Quad-core |
| TS-X82 | yes | x86_64 | TVS-682, TVS-682T, TVS-882, TVS-882BR, TVS-882BRT3, TVS-882T, TVS-1282, TVS-1282T, TVS-1282T3 | Intel Pentium G4400 2-core 3.3 GHz / Intel Core i3-7100 2-core 3.9 GHz / Intel Core i5-7500 4-core 3.4 GHz / Intel Core i7-7700 4-core 3.6 GHz |
| TS-X82S | yes | x86_64 | TVS-882ST2, TVS-882ST3 | Intel Core i5-6442EQ 1.9 GHz Quad-core / Intel Core i5-6442EQ 4-core 1.9 GHz / Intel Core i7-6700HQ 4-core 2.6 GHz |
| TS-X82U | yes | x86_64 | TVS-1582TU | Intel Core i5-7500 4-core 3.4 GHz / Intel Core i7-7700 4-core 3.6 GHz |
| TS-X83XU | yes | x86_64 | TS-883XU, TS-883XU-RP, TS-983XU, TS-983XU-RP, TS-1283XU-RP, TS-1683XU-RP, TS-2483XU-RP, TS-h1283XU-RP, TS-h1683XU-RP, TS-h2483XU-RP | Intel Xeon E-2124 4-core 3.3 GHz / Intel Xeon E E-2136 6-core / 12-thread / Intel Xeon E E-2136/E-2236 6-core |
| TS-X85 | yes | x86_64 | TS-1685, TS-h686, TS-h886 | Intel Xeon D-1521 4-core 2.4 GHz / Intel Xeon D-1531 6-core 2.2 GHz / Intel Xeon D-1602 2-core/4-thread / Intel Xeon D-1622 4-core/8-thread |
| TS-X85U | yes | x86_64 | TS-1886XU-RP, TS-h1886XU-RP, TS-h1886XU-RP R2 | Intel Xeon D-1622 4-core 2.60 GHz / Intel Xeon D-1602 2-core 2.50 GHz / Intel Xeon D-1622 4-core |
| TS-X87XU | yes | x86_64 | TS-h987XU-RP, TS-h1887XU-RP, TS-h2287XU-RP, TS-h3087XU-RP | Intel Xeon E-2336 6C 12T 2.9GHz / Intel Xeon E-2334 4C 8T 3.4GHz / Intel Xeon E-2378 8C 16T 2.6GHz |
| TS-X88 | yes | x86_64 | TS-2888X, TVS-h1288X, TVS-h1688X | Intel Xeon W-2195 18-core 2.3 GHz / Intel Xeon W-2175 14-core 2.5 GHz / Intel Xeon W-2145 8-core 3.7 GHz / Intel Xeon W-2133 6-core 3.6 GHz / Intel Xeon W-2123 4-core 3.6 GHz / Intel Xeon W-1250 6-core/12-thread |
| TS-X88A | yes | x86_64 | TVS-AIh1688ATX | Intel Core Ultra 9, 24 (8P+16E) core, 24 Threads / Intel Core Ultra 7, 20 (8P+12E) core, 20 Threads |
| TS-X88U | yes | x86_64 | TS-h3088XU-RP | Intel Xeon W-1270 8-core/16-thread / Intel Xeon W-1250 6-core/12-thread |
| TS-X89AXU | - | x86_64 | TDS-h6889AXU-RP | 2 x Intel Xeon Silver 12-core |
| TS-X89FU | yes | x86_64 | TDS-h2489FU, TDS-h2489FU R2 | 2 x Intel Xeon Silver 4314 16-core/32-thread / 2 x Intel Xeon Silver 4309Y 8-core/16-thread |
| TS-X89U | yes | x86_64 | TDS-16489U | Intel E5-2620 v3 6-core 2.4 GHz x2 *Available with customization requirement / Intel E5-2630 v3 8-core 2.4 GHz x2 *Available with customization requirement |
| TS-X90 | yes | x86_64 | TS-h1290FX | AMD EPYC 7232P/7252 8-core/16-thread / AMD EPYC 7302P 16-core/32-thread |
| TS-X90U | yes | x86_64 | TS-h1090FU, TS-h2490FU | AMD EPYC 7302P 16-core/32-thread / AMD EPYC 7232P/7252 8-core/16-thread |
| TS-XA28A | not yet | aarch64 | TS-230, TS-328 | Realtek RTD1296 4-core 1.4GHz / Realtek RTD 1296 ARM Cortex-A53 4-core 1.4 GHz |
| TS-XA73 | yes | x86_64 | TS-473, TS-673, TS-873 | AMD R-Series RX-421ND 4-core 2.1 GHz |
| TS-XA82 | yes | x86_64 | TVS-951X | Intel Celeron 3865U 2-core 1.8 GHz |
| TS-i410X | yes | x86_64 | TS-410E, TS-i410X | Intel Celeron J6412 4-core/4-thread / Intel Atom x6425E 4-core/4-thread |
| TVS-X63 | not yet | x86_64 | TS-563, TS-963X, TVS-463, TVS-663, TVS-863, TVS-863+ | AMD G-Series GX-420MC quad-core 2.0 GHz / AMD G-Series GX-420MC 4-core 2.0 GHz / AMD G-series GX-424CC quad-core 2.4 GHz with Radeon graphics |
| TVS-X71 | - | x86_64 | TVS-471, TVS-671, TVS-871, TVS-871T | Intel Pentium G3250 2-core 3.1 GHz / Intel Core i3-4150 2-core 3.5 GHz / TVS-671-i3-4G: Dual-core Intel Core i3-4150 3.5 GHz TVS-671-i5-8G: Quad-core Intel Core i5-4590S 3.0 GHz / Intel Core i5-4590S 4-core 3.0 GHz / Intel Core i7-4790S 4-core 3.2 GHz / TVS-871T-i5-16G: Quad-core Intel Core i5-4590S 3.0GHz TVS-871T-i7-16G: Quad-core Intel Core i7-4790S 3.2GHz |
| TVS-X71U | - | x86_64 | TVS-471U, TVS-471U-RP, TVS-871U-RP, TVS-1271U-RP | TVS-471U-PT-4G: Dual-core Intel Pentium G3250 3.1 GHz TVS-471U-i3-4G: Dual-core Intel Core i3-4150 3.5 GHz / TVS-871U-RP-PT-4G: Dual-core Intel Pentium G3250 3.1 GHz TVS-871U-RP-i3-4G: Dual-core Intel Core i3-4150 3.5 GHz TVS-871U-RP-i5-8G: Quad-core Intel Core i5-4590S 3.0 GHz / TVS-1271U-RP-PT-4G: Dual-core Intel Pentium G3250 3.1 GHz TVS-1271U-RP-i3-8G: Dual-core Intel Core i3-4150 3.5 GHz TVS-1271U-RP-i5-16G : Quad-core Intel Core i5-4590S 3.0 GHz TVS-1271U-RP-i7-32G: Quad-core Intel Core i7-4790S 3.2 GHz |
| TVS-X73 | yes | x86_64 | TVS-473, TVS-473e, TVS-673, TVS-673e, TVS-873, TVS-873e | AMD R-Series RX-421BD quad-core 2.1 GHz / AMD R-Series RX-421BD 4-core |
