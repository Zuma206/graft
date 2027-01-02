package tests

import "../lexing"
import "core:fmt"
import "core:io"
import "core:log"
import "core:os"
import "core:strings"
import "core:testing"

@(test)
test_lexing :: proc(t: ^testing.T) {
	run_test_suite(t, "lexing", proc(source: string, w: io.Writer) {
		result := lexing.lex(source)
		defer lexing.destroy(result)
		for err in result.errors {
			fmt.wprintfln(w, "ERROR %q %d:%d", err.source, err.line_number, err.line_character)
		}
		for token in result.tokens {
			fmt.wprintfln(
				w,
				"%v %q %d:%d",
				token.kind,
				token.source,
				token.line_number,
				token.line_character,
			)
		}
	})
}

run_test_suite :: proc(t: ^testing.T, folder: string, test: proc(source: string, w: io.Writer)) {
	glob, join_path_err := os.join_path({"./tests", folder, "*.src"}, context.allocator)
	defer if join_path_err == nil do delete(glob)
	if !testing.expect(t, join_path_err == nil, "join path failed") {
		log.error(join_path_err)
		return
	}
	source_files, glob_err := os.glob(glob)
	defer if glob_err == nil {
		for source_file in source_files do delete(source_file)
		delete(source_files)
	}
	testing.expectf(t, len(source_files) > 0, "no source files in %q", folder)
	for source_file in source_files {
		source, read_err := os.read_entire_file(source_file, context.allocator)
		defer if read_err == nil do delete(source)
		if !testing.expectf(t, read_err == nil, "source file error: %q", source_file) {
			log.error(read_err)
			continue
		}
		result := strings.builder_make()
		defer strings.builder_destroy(&result)
		test(string(source), strings.to_writer(&result))
		filename := source_file[:len(source_file) - len(os.ext(source_file))]
		result_file := strings.concatenate({filename, ".result"})
		defer delete(result_file)
		write_err := os.write_entire_file(result_file, result.buf[:])
		if !testing.expectf(t, write_err == nil, "result file error: %q", result_file) {
			log.error(write_err)
			continue
		}
		expected_file := strings.concatenate({filename, ".expected"})
		defer delete(expected_file)
		expected: []byte
		expected, write_err = os.read_entire_file(expected_file, context.allocator)
		defer if write_err == nil do delete(expected)
		if !testing.expectf(t, write_err == nil, "expected file error: %q", expected_file) {
			log.error(write_err)
			continue
		}
		result_ok := strings.to_string(result) == string(expected)
		if !testing.expectf(t, result_ok, "unexpected result: %q", result_file) {
			log.warnf(
				"check the diff with: `git diff --no-index %q %q`",
				expected_file,
				result_file,
			)
		}
	}
}
