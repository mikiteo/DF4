#include <stdio.h>
#include "platform.h"
#include "xil_printf.h"

#include "xparameters.h"
#include "xil_io.h"


int main()
{
    init_platform();
    while (1) {
        Xil_Out32(XPAR_AXI_GPIO_OUT_WRAPPER_0_BASEADDR, Xil_In32(XPAR_AXI_GPIO_IN_WRAPPER_0_BASEADDR));
    }
    cleanup_platform();

    return 0;
}
