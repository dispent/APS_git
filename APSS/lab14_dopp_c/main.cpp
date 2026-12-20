#include <cstdint>
#include "platform.h"

extern "C" void int_handler() {
	uint32_t x = sw_ptr->value;
	led_ptr->value = (x != 0u) && ((x & (x - 1u)) == 0u);
}

int main() {}