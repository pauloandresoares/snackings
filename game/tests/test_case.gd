class_name TestCase
extends RefCounted
## Minimal assertion base for the headless test runner. Methods named test_* run in file order.

var failures := PackedStringArray()


func assert_true(condition: bool, message: String = "expected true") -> void:
	if not condition:
		failures.append(message)


func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	if actual != expected:
		failures.append("%s expected <%s> got <%s>" % [message, expected, actual])


func assert_has_error(errors: PackedStringArray, fragment: String) -> void:
	for error: String in errors:
		if error.contains(fragment):
			return
	failures.append("no error containing '%s' in %s" % [fragment, errors])
