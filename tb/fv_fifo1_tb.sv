module fv_fifo1 #(
	parameter DSIZE =8,
	parameter ASIZE =4
	)
	(
		input logic [DSIZE-1:0] rdata,
		input logic             wfull,
		input logic		rempty,
		input logic [DSIZE-1:0] wdata,
		input logic		winc,
		input logic		wclk,
		input logic		wrst_n,
		input logic		rinc,
		input logic		rclk,
		input logic		rrst_n
);

// reset behavior

property reset_chk_rclk_domain;
	@(posedge rclk) disable iff(rrst_n)
	!rrst_n 
	|-> 
	##0 rempty
	##0 rptr_empty.rptr == {ASIZE{1'b0}};
endproperty

property reset_chk_wclk_domain;
	@(posedge wclk) disable iff(wrst_n)
	!wrst_n
	|->
	##0 !wfull
	##0 wptr_full.wptr == {ASIZE{1'b0}};
endproperty

//R_DOMAIN_RST_CHK: assert property(reset_chk_rclk_domain);
//W_DOMAIN_RST_CHK: assert property(reset_chk_wclk_domain);

//================= basic write start ==================

property write_data_not_full;
	logic [DSIZE-1:0] fv_sampled_data;
	logic [ASIZE-1:0] fv_waddr;
	@(posedge wclk) disable iff(!wrst_n)
	##0 winc
	##0 (!wfull,fv_sampled_data = wdata)
	##0 (1'b1,fv_waddr = fifomem.waddr)
	|=> fifomem.mem[fv_waddr] == fv_sampled_data;
endproperty

WRITE_DATA_NO_FULL_CHK: assert property(write_data_not_full);

property write_overflow_chk; // optimization
	logic [DSIZE-1:0] old_data;
	@(posedge wclk) disable iff(!wrst_n)
	##0 winc
	##0 (wfull,old_data =fifomem.mem[fifomem.waddr] )
	|=> fifomem.mem[fifomem.waddr] == old_data;
endproperty

WRITE_OVERFLOW_CHK: assert property(write_overflow_chk);

property full_wprt_chk;
	@(posedge wclk) disable iff(!wrst_n)
	##0 winc
	##0 wfull
	|-> ##1 fifo1.waddr == $past(fifo1.waddr);
endproperty

FULL_WPTR_CHK: assert property(full_wprt_chk);

//============= basic write end ========
//

//============= basic read start =======


property read_data_not_empty; // optimization
	logic [DSIZE-1:0] fv_sampled_data;
	logic [ASIZE-1:0] fv_raddr;
	@(posedge rclk) disable iff(!rrst_n)
	##0 rinc
	##0(!rempty,fv_sampled_data = fifomem.mem[fifo1.raddr])
	|-> rdata == fv_sampled_data;
endproperty

READ_NO_EMPTY_CHK: assert property(read_data_not_empty);



property empty_rptr_chk;
	@(posedge rclk) disable iff(!rrst_n)
	##0 rinc
	##0 rempty
	|-> ##1 fifo1.raddr == $past(fifo1.raddr);
endproperty

EMPTY_RPTR_CHK: assert property(empty_rptr_chk);

//============= basic read end ===========
//
//
//============= empty & full chk begin =======

property empty_chk;
	@(posedge rclk) disable iff(!rrst_n)
	##0 rptr_empty.rptr == rptr_empty.rq2_wptr
	|-> ($rose(rempty) || rempty);
endproperty

EMPTY_CHK: assert property(empty_chk);

property full_chk;
	@(posedge wclk) disable iff(!wrst_n)
	##0 wptr_full.wptr[ASIZE:ASIZE-1] == ~wptr_full.wq2_rptr[ASIZE:ASIZE-1]
	##0 wptr_full.wptr[ASIZE-2:0] == wptr_full.wq2_rptr[ASIZE-2:0]
	|-> ($rose(wfull) || wfull);
endproperty

FULL_CHK: assert property(full_chk);

//============ empty & full chk end ====
//
//===== grey_code chk begin ============

property grey_code_chk(clk,rst_n,ptr);
	@(posedge clk) disable iff(!rst_n)
	$changed(ptr) |-> $onehot(ptr ^ $past(ptr));
endproperty

WGREY_CODE_CHK: assert property(grey_code_chk(wclk,wrst_n,wptr_full.wptr));
RGREY_CODE_CHK: assert property(grey_code_chk(rclk,rrst_n,rptr_full.rptr));

property sync_chk(clk,rst_n,ptr,sync_ptr);
	@(posedge clk) disable iff(!rst_n)
	1'b1 |-> $past(ptr,2) == sync_ptr;
endproperty

SYNC_CHK_R2W: assert property(sync_chk(wclk,wrst_n,sync_r2w.rptr,sync_r2w.wq2_rptr));
SYNC_CHK_W2R: assert property(sync_chk(rclk,rrst_n,sync_w2r.wptr,sync_w2r.rq2_wptr));
//================== grey_code chk end ============


//============= data_integrity ===============

logic [ASIZE-1:0] fv_addr;

assume property(@(posedge wclk) disable iff(!wrst_n) 1'b1 |-> ##1 $stable(fv_addr));

logic [DSIZE-1:0] fv_mem;
logic fv_valid;

always @(posedge wclk) begin
	if(!wrst_n) fv_valid <= 1'b0;
	else if(winc && !wfull) begin
		if(wptr_full.wbin[ASIZE-1:0] == fv_addr) begin
			fv_mem <= wdata;
			fv_valid <= 1'b1;
		end
	end
end

property p_data_integrity;
	@(posedge rclk) disable iff(!rrst_n)
	fv_valid && rinc && !rempty && (rptr_empty.rbin[ASIZE-1:0] == fv_addr) |-> rdata == fv_mem;
endproperty


property full_cover;
	@(posedge wclk) disable iff(!wrst_n)
	$rose(wfull) ##[+] ##1 $fell(wfull) ##[+] ##1 $rose(wfull);
endproperty

property empty_cover;
	@(posedge rclk) disable iff(!rrst_n)
	$rose(rempty) |=> s_eventually($rose(rempty));
endproperty

cover property(full_cover);
cover property(empty_cover);

endmodule

bind fifo1 fv_fifo1 tb(.*);

