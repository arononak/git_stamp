.PHONY: check format format-check analyze tests_unit publish-dry-run publish generate_version_file

DART_DIRS = bin lib example/lib/main.dart example/test example/integration_test tool

check: format-check analyze tests_unit publish-dry-run

format:
	dart format $(DART_DIRS)

format-check:
	dart format --output=none --set-exit-if-changed $(DART_DIRS)

analyze:
	flutter analyze --no-fatal-infos

tests_unit:
	$(MAKE) -C example tests_unit

publish-dry-run:
	dart pub publish --dry-run

publish:
	dart pub publish

generate_version_file:
	dart run tool/generate_version.dart