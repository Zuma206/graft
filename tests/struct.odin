package tests

import "../lexing"
import "../parsing"
import "core:log"
import "core:slice"
import "core:testing"

expect_struct :: proc(t: ^testing.T, got: ^parsing.Struct, expected: ^parsing.Struct) -> bool {
	expect(t, "identifier", got.identifier.source, expected.identifier.source)
	expect(t, "amount of attributes", len(got.attributes), len(expected.attributes)) or_return
	for got_attribute, i in got.attributes {
		expected_attribute := expected.attributes[i]
		expect(
			t,
			"attribute identifier",
			got_attribute.identifier.source,
			expected_attribute.identifier.source,
		)
	}
	return true
}

@(test)
test_parse_struct :: proc(t: ^testing.T) {
	source :: "struct Person {name string\nage int}"
	expected := parsing.Struct {
		identifier = &lexing.Token{source = "Person"},
		attributes = slice.to_dynamic(
			[]^parsing.Attribute {
				&{identifier = &{source = "name"}, type = &{source = "string"}},
				&{identifier = &{source = "age"}, type = &{source = "int"}},
			},
		),
	}
	defer delete(expected.attributes)

	result := lexing.lex(source)
	defer lexing.destroy(result)
	testing.expect(t, len(result.errors) == 0, "unexpected lex errors")

	parser := parsing.parser_make()
	defer parsing.destory(parser)
	got, err := parsing.parse(parser, result.tokens, parsing.parse_struct)
	if !testing.expect(t, err == nil, "parse failed") {
		log.fatal(err)
		testing.fail_now(t)
	}

	expect_struct(t, got, &expected)
}
