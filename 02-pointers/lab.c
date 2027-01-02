#include <stdio.h>

int main(void)
{
    int value = 0x11223344;
    int *ptr = &value;

    *ptr = 0x55667788;

    printf("Value: 0x%x\n", (unsigned int)value);
    return 0;
}
