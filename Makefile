SUPER_DIR = $(CURDIR)/../super

# The test runner in the super repo, which cargo builds if needed. Despite its
# name, "--runtime go" means to run each test with the --super binary. The empty
# skip list replaces the one for super's own tests.
RUN_ZTESTS = cd $(SUPER_DIR) && cargo run --quiet --release -p xtask -- \
	ztest --tree $(CURDIR) --runtime go --super target/release/super --skip-list /dev/null

# This enables a shortcut to run only the tests with TEST in their path, e.g.:
#  make TEST=select1/ztests-1/q0.yaml
ifneq "$(TEST)" ""
test-one: test-run
endif

test-sqllogic:
	@failed=""; \
	for set in sqlite/select random/aggregates random/expr random/groupby random/select; do \
		echo "Running $$set tests"; \
		($(RUN_ZTESTS) $$set) || failed="$${failed}\n$$set"; \
	done; \
	if [ -n "$$failed" ]; then \
		echo "\nFailed test sets:\n=================$${failed}\n"; \
		exit 1; \
	else \
		echo "All test sets passed!"; \
	fi

test-run:
	@$(RUN_ZTESTS) '$(TEST)'
