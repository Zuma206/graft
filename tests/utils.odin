package tests
import "core:testing"

expect :: proc {
	expect_string,
	expect_value,
}

expect_string :: proc(t: ^testing.T, name: string, got: string, expected: string) -> bool {
	return testing.expectf(
		t,
		got == expected,
		"unexpected %s: got %q expected %q",
		name,
		got,
		expected,
	)
}

expect_value :: proc(t: ^testing.T, name: string, got: $T, expected: T) -> bool {
	return testing.expectf(
		t,
		got == expected,
		"unexpected %s: got %v expected %v",
		name,
		got,
		expected,
	)
}
