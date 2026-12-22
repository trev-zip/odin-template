package odin_template

import "core:testing"

@(test)
test_hello :: proc(t: ^testing.T) {
	greeting := hello("world")
	defer delete(greeting)
	testing.expect_value(t, greeting, "Hello, world!")
}
