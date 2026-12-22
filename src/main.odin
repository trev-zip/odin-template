package odin_template

import "core:fmt"

main :: proc() {
	greeting := hello("world")
	defer delete(greeting)
	fmt.println(greeting)
}
