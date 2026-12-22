// Package odin_template says hello.
package odin_template

import "core:fmt"

// hello returns a greeting for name. The caller owns the returned string.
hello :: proc(name: string, allocator := context.allocator) -> string {
	return fmt.aprintf("Hello, %s!", name, allocator = allocator)
}
