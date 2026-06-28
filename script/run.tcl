clear -all

analyze -sv12 -f RTL/vcode.f
analyze -sv12 fv_fifo.v

elaborate -top fifo1 -create_related_covers {precondition witness}

clock wclk
clock rclk -factor 2

reset {~wrst_n ~rrst_n}

prove -all



