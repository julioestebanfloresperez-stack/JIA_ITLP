/*
 * Dado electronico (1 a 6) con display de 7 segmentos
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_dice (
    input  wire [7:0] ui_in,    // ui_in[0] = boton de lanzar
    output wire [7:0] uo_out,   // uo_out[6:0] = segmentos a..g, uo_out[7] = punto
    input  wire [7:0] uio_in,   // no usado
    output wire [7:0] uio_out,  // no usado
    output wire [7:0] uio_oe,   // todos como entradas
    input  wire       ena,      // no usado
    input  wire       clk,      // reloj
    input  wire       rst_n     // reset activo en bajo
);

    // 1) Sincronizador de 2 flip-flops para el boton (evita metaestabilidad)
    reg btn_s1, btn_s2;
    always @(posedge clk) begin
        if (!rst_n) begin
            btn_s1 <= 1'b0;
            btn_s2 <= 1'b0;
        end else begin
            btn_s1 <= ui_in[0];
            btn_s2 <= btn_s1;
        end
    end

    // 2) Contador de caras 1..6 (gira mientras el boton esta presionado)
    reg [2:0] face;
    always @(posedge clk) begin
        if (!rst_n)
            face <= 3'd1;
        else if (btn_s2)
            face <= (face == 3'd6) ? 3'd1 : face + 3'd1;
    end

    // 3) Decodificador a 7 segmentos (a=bit0 ... g=bit6, activo en alto)
    reg [6:0] seg;
    always @(*) begin
        case (face)
            3'd1:    seg = 7'b0000110;
            3'd2:    seg = 7'b1011011;
            3'd3:    seg = 7'b1001111;
            3'd4:    seg = 7'b1100110;
            3'd5:    seg = 7'b1101101;
            3'd6:    seg = 7'b1111101;
            default: seg = 7'b0000001;
        endcase
    end

    // 4) Salidas
    assign uo_out  = {btn_s2, seg};  // el punto decimal se enciende mientras "rueda"
    assign uio_out = 8'b0;
    assign uio_oe  = 8'b0;

    // Evitar warnings de señales sin usar
    wire _unused = &{ena, uio_in, ui_in[7:1], 1'b0};

endmodule
