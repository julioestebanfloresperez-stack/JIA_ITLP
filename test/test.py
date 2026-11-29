# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

# Codigos de 7 segmentos de las caras 1..6 (bit7 = punto decimal = 0)
FACES = {0x06, 0x5B, 0x4F, 0x66, 0x6D, 0x7D}


@cocotb.test()
async def test_dado(dut):
    dut._log.info("Inicio")

    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())

    # Reset
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 5)

    # Despues del reset muestra la cara 1 y el punto apagado
    assert int(dut.uo_out.value) == 0x06, "Tras el reset debe mostrar el 1"

    vistos = set()
    for hold in range(3, 10):
        # Presionar el boton: el punto decimal debe encenderse
        dut.ui_in.value = 1
        await ClockCycles(dut.clk, hold)
        assert (int(dut.uo_out.value) & 0x80) != 0, "El punto debe encenderse al rodar"

        # Soltar el boton: debe quedar una cara valida y estable
        dut.ui_in.value = 0
        await ClockCycles(dut.clk, 5)
        valor = int(dut.uo_out.value)
        assert (valor & 0x80) == 0, "El punto debe apagarse al soltar"
        assert valor in FACES, f"Valor invalido en el display: {valor:#04x}"

        await ClockCycles(dut.clk, 5)
        assert int(dut.uo_out.value) == valor, "El resultado debe mantenerse estable"
        vistos.add(valor)

    # Con distintos tiempos de presion deben salir caras diferentes
    assert len(vistos) > 1, "El dado siempre da el mismo resultado"
    dut._log.info(f"Caras observadas: {len(vistos)}")
