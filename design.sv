// 4-bit UP/DOWN counter that counts "4" twice
// while counting DOWN (uses SystemVerilog enum)
// File: design.sv

module updown_counter_4twice (
    input logic clk,
    input logic rst, // asynchronous active-high reset
    input logic dir_in, // 1 = UP, 0 = DOWN
    output logic [3:0] count
);

// Enum for count direction
typedef enum logic {DOWN = 1'b0, UP = 1'b1} dir_t;

// Enum for FSM state
// NORMAL : regular counting
// REPEAT_4 : count is held at 4 for one extra clock (second "4")
typedef enum logic {NORMAL = 1'b0, REPEAT_4 = 1'b1} state_t;

dir_t dir;
state_t state;

assign dir = dir_t'(dir_in); // cast input bit to enum type

always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        count <= 4'd0;
        state <= NORMAL;
    end
    else begin
        case (state)

            NORMAL: begin
                if (dir == UP) begin
                    count <= count + 4'd1;
                end
                else begin // DOWN
                    if (count == 4'd4) begin
                        count <= 4'd4; // hold 4 -> shows "4" a second time
                        state <= REPEAT_4;
                    end
                    else begin
                        count <= count - 4'd1;
                    end
                end
            end

            REPEAT_4: begin
                state <= NORMAL;
                if (dir == DOWN) count <= count - 4'd1; // 4 -> 3
                else count <= count + 4'd1; // direction changed
            end

        endcase
    end
end

endmodule
